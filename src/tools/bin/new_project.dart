// ignore_for_file: lines_longer_than_80_chars

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:path/path.dart' as p;

const String toolVersion = '0.1.0';

Future<void> main(List<String> arguments) async {
  final runner = NewProjectCommandRunner();
  try {
    final exitCode = await runner.run(arguments);
    if (exitCode != 0) {
      exit(exitCode);
    }
  } on UsageException catch (error) {
    if (error.message.isNotEmpty) {
      stderr
        ..writeln()
        ..writeln(error.message);
    }
    stderr
      ..writeln()
      ..writeln(error.usage);
    exit(64);
  } on ToolFailure catch (error) {
    stderr
      ..writeln()
      ..writeln('❌ ${error.message}')
      ..writeln();
    exit(error.exitCode);
  } on Exception catch (error, stackTrace) {
    stderr
      ..writeln()
      ..writeln('❌ Unexpected error: $error')
      ..writeln();
    if (arguments.contains('-v') || arguments.contains('--verbose')) {
      stderr
        ..writeln('Stack trace:')
        ..writeln(stackTrace)
        ..writeln();
    }
    exit(1);
  }
}

class NewProjectCommandRunner extends CommandRunner<int> {
  NewProjectCommandRunner()
      : super(
          'new_project.dart',
          'Automation utilities for flutter_base_source.',
        ) {
    argParser
      ..addFlag(
        'verbose',
        abbr: 'v',
        help: 'Show verbose output from subprocesses.',
        negatable: false,
      )
      ..addFlag(
        'version',
        help: 'Print the tool version.',
        negatable: false,
      );

    addCommand(NewProjectCommand());
  }

  @override
  Future<int> run(Iterable<String> args) async {
    final results = parse(args);

    if (results['version'] == true) {
      stdout.writeln('tools.dart version: $toolVersion');
      return 0;
    }

    if (results.command == null) {
      throw UsageException('No command specified.', usage);
    }

    final commandExitCode = await runCommand(results);
    return commandExitCode ?? 0;
  }
}

class NewProjectCommand extends Command<int> {
  NewProjectCommand() {
    argParser
      ..addOption(
        'repo',
        help: 'Override the template repository URL.',
      )
      ..addOption(
        'path',
        help: 'Destination path for the new project '
            '(defaults to current directory).',
      )
      ..addOption(
        'git-remote',
        help:
            'Name of git remote to use to detect repository URL (e.g. origin_gitlab, origin, upstream).',
      )
      ..addFlag(
        'non-interactive',
        abbr: 'y',
        help:
            'Non-interactive mode: do not prompt for selection, fail if auto-detection fails.',
        negatable: false,
      );
  }

  @override
  String get name => 'new';

  @override
  String get description =>
      'Create a new monorepo project from the selected template.';

  @override
  String get invocation =>
      'new_project.dart new <template> <project-directory> '
      '[--path <destination-path>] [--git-remote <remote-name>] [--non-interactive]';

  static const Map<String, String> _templateBranches = <String, String>{
    'bloc': 'base/bloc',
    'riverpod': 'base/riverpod',
  };

  @override
  Future<int> run() async {
    final results = argResults!;
    final positionalArguments = results.rest;

    if (positionalArguments.length != 2) {
      stderr
        ..writeln(
          '❌ Error: Expected <template> and <project-directory> arguments.',
        )
        ..writeln();
      throw UsageException(
        'Missing required arguments.',
        usage,
      );
    }

    final templateKey = positionalArguments.first.toLowerCase();
    final targetDirectoryName = positionalArguments.last;

    final branchName = _templateBranches[templateKey];
    if (branchName == null) {
      stderr
        ..writeln('❌ Error: Unsupported template "$templateKey".')
        ..writeln(
          '   Supported templates: ${_templateBranches.keys.join(', ')}',
        )
        ..writeln();
      throw UsageException(
        'Invalid template specified.',
        usage,
      );
    }

    final verbose = globalResults?['verbose'] == true;
    final overrideRepoUrl = results['repo'] as String?;
    final gitRemoteFlag = results['git-remote'] as String?;
    final nonInteractive = results['non-interactive'] == true;
    final destinationPath = results['path'] as String?;

    // Determine the base path for the new project
    final basePath = destinationPath ?? Directory.current.path;
    final targetDirectory =
        Directory(p.join(basePath, targetDirectoryName)).absolute;

    if (targetDirectory.existsSync()) {
      stderr
        ..writeln('❌ Error: Target directory already exists.')
        ..writeln('   Path: ${targetDirectory.path}')
        ..writeln();
      throw ToolFailure(
        'Cannot create project in existing directory.',
        exitCode: 64,
      );
    }

    String repositoryUrl;
    try {
      repositoryUrl = overrideRepoUrl ??
          await _resolveRepositoryUrl(
            remoteName: gitRemoteFlag,
            nonInteractive: nonInteractive,
          );
    } catch (e) {
      stderr
        ..writeln('❌ Error: Unable to determine repository URL.')
        ..writeln('   Use --repo flag to specify it explicitly.')
        ..writeln();
      rethrow;
    }

    stdout
      ..writeln()
      ..writeln('🚀 Creating new Flutter monorepo project')
      ..writeln('   Template: $templateKey')
      ..writeln('   Branch: $branchName')
      ..writeln('   Destination: ${targetDirectory.path}')
      ..writeln();

    try {
      await _cloneTemplate(
        repositoryUrl,
        branchName,
        targetDirectory,
        verbose: verbose,
      );

      await _removeGitDirectory(targetDirectory);

      await _bootstrapMelos(targetDirectory, verbose: verbose);

      stdout
        ..writeln()
        ..writeln('✅ Project created successfully!')
        ..writeln('   Location: ${targetDirectory.path}')
        ..writeln()
        ..writeln('Next steps:')
        ..writeln('   cd ${targetDirectory.path}')
        ..writeln('   make run-main')
        ..writeln();

      return 0;
    } on Exception catch (e) {
      stderr
        ..writeln()
        ..writeln('❌ Project creation failed.')
        ..writeln('   Error: $e')
        ..writeln();

      // Cleanup on failure
      if (targetDirectory.existsSync()) {
        stdout.writeln('🧹 Cleaning up...');
        try {
          await targetDirectory.delete(recursive: true);
          stdout.writeln('   Removed partial installation.');
        } on Exception catch (_) {
          stderr
            ..writeln('⚠️  Warning: Could not clean up directory.')
            ..writeln('   Please manually remove: ${targetDirectory.path}');
        }
      }

      rethrow;
    }
  }

  Future<void> _cloneTemplate(
    String repositoryUrl,
    String branchName,
    Directory targetDirectory, {
    required bool verbose,
  }) async {
    stdout
      ..writeln('📦 Cloning template repository...')
      ..writeln('   Branch: $branchName');

    final result = await _runProcess(
      'git',
      <String>[
        'clone',
        '--branch',
        branchName,
        '--single-branch',
        '--depth',
        '1',
        '--quiet', // Suppress git progress output to stderr
        repositoryUrl,
        targetDirectory.path,
      ],
      verbose: verbose,
    );

    if (result.exitCode != 0) {
      stderr
        ..writeln()
        ..writeln('❌ Failed to clone repository.')
        ..writeln('   Repository: $repositoryUrl')
        ..writeln('   Branch: $branchName')
        ..writeln('   Exit code: ${result.exitCode}')
        ..writeln();
      throw ToolFailure(
        'Git clone operation failed.',
        exitCode: result.exitCode,
      );
    }

    stdout.writeln('   ✓ Template cloned successfully');
  }

  Future<void> _removeGitDirectory(Directory targetDirectory) async {
    stdout.writeln('🔧 Detaching from template repository...');
    final gitDirectory = Directory(p.join(targetDirectory.path, '.git'));

    if (gitDirectory.existsSync()) {
      try {
        await gitDirectory.delete(recursive: true);
        stdout.writeln('   ✓ Removed .git directory');
      } on Exception catch (e) {
        stderr
          ..writeln()
          ..writeln('⚠️  Warning: Could not remove .git directory.')
          ..writeln('   Path: ${gitDirectory.path}')
          ..writeln('   Error: $e')
          ..writeln();
      }
    } else {
      stdout.writeln('   ✓ No .git directory to remove');
    }
  }

  Future<void> _bootstrapMelos(
    Directory targetDirectory, {
    required bool verbose,
  }) async {
    stdout
      ..writeln('📚 Installing dependencies...')
      ..writeln('   Running melos bootstrap');

    final result = await _runProcess(
      'melos',
      <String>['bootstrap'],
      workingDirectory: targetDirectory.path,
      verbose: verbose,
    );

    if (result.exitCode != 0) {
      stderr
        ..writeln()
        ..writeln('❌ Failed to install dependencies.')
        ..writeln('   Command: melos bootstrap')
        ..writeln('   Working directory: ${targetDirectory.path}')
        ..writeln('   Exit code: ${result.exitCode}')
        ..writeln()
        ..writeln('You can try running the following manually:')
        ..writeln('   cd ${targetDirectory.path}')
        ..writeln('   melos bootstrap')
        ..writeln();
      throw ToolFailure(
        'Melos bootstrap failed.',
        exitCode: result.exitCode,
      );
    }

    stdout.writeln('   ✓ Dependencies installed successfully');
  }

  Future<String> _resolveRepositoryUrl({
    String? remoteName,
    bool nonInteractive = false,
  }) async =>
      _resolveRepositoryUrlWithOptions(
        remoteName: remoteName,
        nonInteractive: nonInteractive,
      );

  Future<String> _resolveRepositoryUrlWithOptions({
    String? remoteName,
    bool nonInteractive = false,
  }) async {
    stdout.writeln('🔍 Detecting repository URL...');

    // If a specific remote name is requested, try it first
    if (remoteName != null && remoteName.isNotEmpty) {
      try {
        final url = await _getRemoteUrl(remoteName);
        stdout.writeln('   Using remote: $remoteName -> $url');
        return url;
      } on ToolFailure catch (e) {
        if (nonInteractive) {
          stderr
            ..writeln('❌ Error: Could not read remote.$remoteName.url')
            ..writeln('   ${e.message}')
            ..writeln();
          rethrow;
        }
        // else fallthrough to interactive / heuristic selection
      }
    }

    // Try origin first (backwards compatible)
    try {
      final originUrl = await _getRemoteUrl('origin');
      stdout.writeln('   Using remote: origin -> $originUrl');
      return originUrl;
    } on ToolFailure {
      // continue to heuristics
    }

    // List available remotes
    final remotes = await _listGitRemotes();
    if (remotes.isEmpty) {
      stderr
        ..writeln()
        ..writeln('❌ Unable to determine repository URL from git config.')
        ..writeln(
          '   Make sure you are in a git repository or use --repo flag.',
        )
        ..writeln();
      throw ToolFailure('Could not auto-detect repository URL.');
    }

    // Heuristics: prefer origin_gitlab, then origin, then upstream, then first
    final preferred = <String>['origin_gitlab', 'origin', 'upstream'];
    for (final candidate in preferred) {
      if (remotes.contains(candidate)) {
        final url = await _getRemoteUrl(candidate);
        stdout.writeln('   Selected remote: $candidate -> $url');
        return url;
      }
    }

    if (remotes.length == 1) {
      final only = remotes.first;
      final url = await _getRemoteUrl(only);
      stdout.writeln('   Selected remote: $only -> $url');
      return url;
    }

    if (nonInteractive) {
      // In non-interactive mode, default to the first remote
      final url = await _getRemoteUrl(remotes.first);
      stdout.writeln('   Non-interactive: selected ${remotes.first} -> $url');
      return url;
    }

    // Interactive selection
    final chosen = await _chooseGitRemote(remotes);
    final chosenUrl = await _getRemoteUrl(chosen);
    stdout.writeln('   Selected remote: $chosen -> $chosenUrl');
    return chosenUrl;
  }

  Future<String> _getRemoteUrl(String remoteName) async {
    final result = await _runProcess(
      'git',
      <String>['config', '--get', 'remote.$remoteName.url'],
    );

    if (result.exitCode != 0) {
      throw ToolFailure('Could not read remote.$remoteName.url');
    }

    final stdoutText = (result.stdout as String).trim();
    if (stdoutText.isEmpty) {
      throw ToolFailure('Remote $remoteName has an empty URL');
    }
    return stdoutText;
  }

  Future<List<String>> _listGitRemotes() async {
    final result = await _runProcess(
      'git',
      <String>['remote'],
    );
    if (result.exitCode != 0) {
      return <String>[];
    }
    final text = (result.stdout as String).trim();
    if (text.isEmpty) {
      return <String>[];
    }
    final lines = text.split('\n');
    return lines.map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
  }

  Future<String> _chooseGitRemote(List<String> remotes) async {
    stdout.writeln('Multiple git remotes detected. Please choose one:');
    for (var i = 0; i < remotes.length; i++) {
      stdout.writeln('   ${i + 1}) ${remotes[i]}');
    }
    stdout.write('\nEnter the number of the remote to use: ');
    final input = stdin.readLineSync();
    if (input == null || input.trim().isEmpty) {
      throw ToolFailure('No selection provided');
    }
    final index = int.tryParse(input.trim());
    if (index == null || index < 1 || index > remotes.length) {
      throw ToolFailure('Invalid selection');
    }
    return remotes[index - 1];
  }
}

Future<ProcessResult> _runProcess(
  String executable,
  List<String> arguments, {
  String? workingDirectory,
  bool verbose = false,
}) async {
  if (verbose) {
    stdout.writeln(
      '[verbose] $executable ${arguments.join(' ')} '
      '(cwd: ${workingDirectory ?? Directory.current.path})',
    );
  }

  final result = await Process.run(
    executable,
    arguments,
    workingDirectory: workingDirectory,
    runInShell: true,
  );

  final stdoutText = _coerceProcessOutput(result.stdout);
  final stderrText = _coerceProcessOutput(result.stderr);

  if (verbose && stdoutText.isNotEmpty) {
    stdout.write(stdoutText);
  }

  // Only show stderr if the process failed or in verbose mode
  // Git and other tools often write progress info to stderr which isn't an
  // error
  if (stderrText.isNotEmpty && (result.exitCode != 0 || verbose)) {
    if (result.exitCode != 0) {
      stderr.write(stderrText);
    } else {
      // In verbose mode, write to stdout instead of stderr for non-errors
      stdout.write(stderrText);
    }
  }

  return result;
}

String _coerceProcessOutput(Object? output) {
  if (output is String) {
    return output;
  }
  if (output is List<int>) {
    return utf8.decode(output);
  }
  return output?.toString() ?? '';
}

class ToolFailure implements Exception {
  ToolFailure(this.message, {this.exitCode = 1});

  final String message;
  final int exitCode;

  @override
  String toString() => 'ToolFailure(exitCode: $exitCode, message: $message)';
}
