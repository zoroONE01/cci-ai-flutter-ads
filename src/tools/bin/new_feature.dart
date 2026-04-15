// ignore_for_file: lines_longer_than_80_chars

import 'dart:async';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:path/path.dart' as p;

const String toolVersion = '0.1.0';

Future<void> main(List<String> arguments) async {
  final runner = NewFeatureCommandRunner();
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

class NewFeatureCommandRunner extends CommandRunner<int> {
  NewFeatureCommandRunner()
      : super(
          'new_feature.dart',
          'Create a new feature package with Clean Architecture structure.',
        ) {
    argParser
      ..addFlag(
        'verbose',
        abbr: 'v',
        help: 'Show verbose output.',
        negatable: false,
      )
      ..addFlag(
        'version',
        help: 'Print the tool version.',
        negatable: false,
      );

    addCommand(NewFeatureCommand());
  }

  @override
  Future<int> run(Iterable<String> args) async {
    final results = parse(args);

    if (results['version'] == true) {
      stdout.writeln('new_feature.dart version: $toolVersion');
      return 0;
    }

    if (results.command == null) {
      throw UsageException('No command specified.', usage);
    }

    final commandExitCode = await runCommand(results);
    return commandExitCode ?? 0;
  }
}

class NewFeatureCommand extends Command<int> {
  NewFeatureCommand() {
    argParser
      ..addOption(
        'path',
        help: 'Path to the packages directory (defaults to src/packages).',
        defaultsTo: 'src/packages',
      )
      ..addOption(
        'description',
        help: 'Feature description for pubspec.yaml.',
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
  String get name => 'create';

  @override
  String get description =>
      'Create a new feature package with Clean Architecture structure.';

  @override
  String get invocation =>
      'new_feature.dart create <feature-name> [options] [--git-remote <remote-name>] [--non-interactive]';

  @override
  Future<int> run() async {
    final results = argResults!;
    final positionalArguments = results.rest;

    if (positionalArguments.isEmpty) {
      stderr
        ..writeln('❌ Error: Feature name is required.')
        ..writeln();
      throw UsageException(
        'Missing required argument: <feature-name>',
        usage,
      );
    }

    final featureName = positionalArguments.first;
    final packagesPath = results['path'] as String;
    final description = results['description'] as String?;
    final gitRemoteFlag = results['git-remote'] as String?;
    final nonInteractive = results['non-interactive'] == true;
    final verbose = globalResults?['verbose'] == true;

    // Validate feature name
    if (!_isValidPackageName(featureName)) {
      stderr
        ..writeln('❌ Error: Invalid feature name "$featureName".')
        ..writeln(
          '   Feature name must start with "feature_" and contain only '
          'lowercase letters and underscores.',
        )
        ..writeln();
      throw ToolFailure('Invalid feature name.', exitCode: 64);
    }

    // Determine absolute path
    final packagesDirectory = Directory(packagesPath).absolute;
    final featureDirectory =
        Directory(p.join(packagesDirectory.path, featureName));

    if (featureDirectory.existsSync()) {
      stderr
        ..writeln('❌ Error: Feature directory already exists.')
        ..writeln('   Path: ${featureDirectory.path}')
        ..writeln();
      throw ToolFailure(
        'Feature already exists.',
        exitCode: 64,
      );
    }

    stdout
      ..writeln()
      ..writeln('🚀 Creating new feature package: $featureName')
      ..writeln('   Location: ${featureDirectory.path}')
      ..writeln();

    try {
      if (gitRemoteFlag != null) {
        // Note: This command does not use git remote discovery today, but
        // we accept the flag for parity with other tooling.
        if (nonInteractive) {
          stdout.writeln(
            '⚠️  Note: --git-remote provided (non-interactive); this command does not use it.',
          );
        } else {
          stdout.writeln(
            '⚠️  Note: --git-remote is accepted but not used by this command.',
          );
        }
      }
      await _createFeatureStructure(
        featureDirectory,
        featureName,
        description: description,
        verbose: verbose,
      );

      stdout
        ..writeln()
        ..writeln('✅ Feature created successfully!')
        ..writeln('   Location: ${featureDirectory.path}')
        ..writeln()
        ..writeln('Next steps:')
        ..writeln('   1. Update dependencies in pubspec.yaml if needed')
        ..writeln('   2. Run: melos bootstrap')
        ..writeln('   3. Run: make build (to generate code)')
        ..writeln();

      return 0;
    } on Exception catch (e) {
      stderr
        ..writeln()
        ..writeln('❌ Feature creation failed.')
        ..writeln('   Error: $e')
        ..writeln();

      // Cleanup on failure
      if (featureDirectory.existsSync()) {
        stdout.writeln('🧹 Cleaning up...');
        try {
          await featureDirectory.delete(recursive: true);
          stdout.writeln('   Removed partial installation.');
        } on Exception catch (_) {
          stderr
            ..writeln('⚠️  Warning: Could not clean up directory.')
            ..writeln('   Please manually remove: ${featureDirectory.path}');
        }
      }

      rethrow;
    }
  }

  bool _isValidPackageName(String name) =>
      RegExp(r'^feature_[a-z_]+$').hasMatch(name);

  Future<void> _createFeatureStructure(
    Directory featureDirectory,
    String featureName, {
    required bool verbose,
    String? description,
  }) async {
    stdout.writeln('📁 Creating directory structure...');

    // Create main directories
    final libPath = p.join(featureDirectory.path, 'lib');

    final directories = <String>[
      // Domain layer
      p.join(libPath, 'domain', 'entities'),
      p.join(libPath, 'domain', 'repositories'),
      p.join(libPath, 'domain', 'usecases'),
      p.join(libPath, 'domain', 'failures'),
      p.join(libPath, 'domain', 'value_objects'),
      // Data layer
      p.join(libPath, 'data', 'datasources'),
      p.join(libPath, 'data', 'models'),
      p.join(libPath, 'data', 'repositories'),
      p.join(libPath, 'data', 'services'),
      // Presentation layer
      p.join(libPath, 'presentation', 'providers'),
      p.join(libPath, 'presentation', 'state'),
    ];

    for (final dirPath in directories) {
      final dir = Directory(dirPath);
      await dir.create(recursive: true);
      if (verbose) {
        stdout.writeln('   ✓ Created: $dirPath');
      }
    }

    stdout
      ..writeln('   ✓ Directory structure created')
      ..writeln()
      ..writeln('📝 Creating configuration files...');

    // Create files
    await _createPubspecYaml(featureDirectory, featureName, description);
    await _createReadme(featureDirectory, featureName, description);
    await _createAnalysisOptions(featureDirectory);
    await _createBuildYaml(featureDirectory);
    await _createChangelog(featureDirectory);
    await _createLicense(featureDirectory);
    await _createMainLibraryFile(featureDirectory, featureName);
    await _createBarrelFiles(featureDirectory);

    stdout.writeln('   ✓ Configuration files created');
  }

  Future<void> _createPubspecYaml(
    Directory featureDirectory,
    String featureName,
    String? description,
  ) async {
    final featureNameClean = featureName.replaceAll('feature_', '');
    final descriptionText = description ??
        '${featureNameClean.replaceAll('_', ' ').toUpperCase()} feature with Clean Architecture';

    final content = '''
name: $featureName
description: "$descriptionText"
version: 0.0.1
publish_to: none

environment:
  sdk: ^3.5.4

dependencies:
  flutter:
    sdk: flutter

  # Workspace packages
  core:
    path: ../core
  core_domain:
    path: ../core_domain
  core_configuration:
    path: ../core_configuration

  # State Management
  flutter_riverpod: ^3.0.3
  riverpod_annotation: ^3.0.3

  # Utilities
  dio: ^5.9.0
  equatable: ^2.0.7
  freezed_annotation: ^3.1.0
  json_annotation: ^4.9.0
  retrofit: ^4.9.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  build_runner: ^2.4.12
  riverpod_generator: ^3.0.3
  freezed: ^3.2.3
  json_serializable: ^6.8.0
  retrofit_generator: ^10.0.0
''';

    final file = File(p.join(featureDirectory.path, 'pubspec.yaml'));
    await file.writeAsString(content);
  }

  Future<void> _createReadme(
    Directory featureDirectory,
    String featureName,
    String? description,
  ) async {
    final featureNameClean = featureName.replaceAll('feature_', '');
    final featureTitle = featureNameClean
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
    final descriptionText =
        description ?? '$featureTitle feature with Clean Architecture';

    final content = '''
# $featureTitle Feature

$descriptionText

## Features

- **Clean Architecture**: Organized in 3 layers (Domain, Data, Presentation)
- **Riverpod State Management**: Using `riverpod_generator` for type-safe providers
- **Code Generation**: Freezed for immutable models, JSON serialization

## Architecture

### Domain Layer (`domain/`)

- **Entities**: Business objects
- **Value Objects**: Validated value types
- **Repositories**: Interfaces for data access
- **Use Cases**: Business logic operations
- **Failures**: Domain-specific error types

### Data Layer (`data/`)

- **Models**: DTOs with JSON support
- **Data Sources**: Remote and local data sources
- **Services**: API services (using Retrofit)
- **Repository Implementation**: Concrete implementations of domain repositories

### Presentation Layer (`presentation/`)

- **State**: UI state models (using Freezed)
- **Providers**: Riverpod providers for dependency injection and state management

## Usage

### 1. Add to pubspec.yaml

```yaml
dependencies:
  $featureName:
    path: ../../packages/$featureName
```

### 2. Run Code Generation

```bash
# Generate freezed, riverpod, and json_serializable code
make build

# Or for this package only
cd src/packages/$featureName
fvm dart run build_runner build --delete-conflicting-outputs
```

### 3. Import and Use

```dart
import 'package:$featureName/$featureName.dart';
```

## Testing

```bash
# Run tests
make test

# Run tests with coverage
make test-coverage
```

## Dependencies

- `flutter_riverpod` - State management
- `riverpod_annotation` - Code generation annotations
- `freezed` - Immutable models and unions
- `core` - Network, storage utilities
- `core_domain` - Domain primitives (Either, UseCase, etc.)

## License

See LICENSE file in the package root.
''';

    final file = File(p.join(featureDirectory.path, 'README.md'));
    await file.writeAsString(content);
  }

  Future<void> _createAnalysisOptions(Directory featureDirectory) async {
    const content = '''
include: package:flutter_lints/flutter.yaml

linter:
  rules:
    - prefer_const_constructors
    - prefer_const_literals_to_create_immutables
''';

    final file = File(p.join(featureDirectory.path, 'analysis_options.yaml'));
    await file.writeAsString(content);
  }

  Future<void> _createBuildYaml(Directory featureDirectory) async {
    const content = r'''
targets:
  $default:
    builders:
      freezed:
        options:
          # Generates copyWith method
          copyWith: true
          # Generates == operator override
          equal: true
          # Generates JSON serialization methods
          json: true
      json_serializable:
        options:
          explicit_to_json: true
          field_rename: snake_case
''';

    final file = File(p.join(featureDirectory.path, 'build.yaml'));
    await file.writeAsString(content);
  }

  Future<void> _createChangelog(Directory featureDirectory) async {
    const content = '''
## 0.0.1

* Initial release.
''';

    final file = File(p.join(featureDirectory.path, 'CHANGELOG.md'));
    await file.writeAsString(content);
  }

  Future<void> _createLicense(Directory featureDirectory) async {
    final content = 'Copyright (c) ${DateTime.now().year}\n';

    final file = File(p.join(featureDirectory.path, 'LICENSE'));
    await file.writeAsString(content);
  }

  Future<void> _createMainLibraryFile(
    Directory featureDirectory,
    String featureName,
  ) async {
    const content = '''
library;

export 'data/data.dart';
export 'domain/domain.dart';
export 'presentation/presentation.dart';
''';

    final file =
        File(p.join(featureDirectory.path, 'lib', '$featureName.dart'));
    await file.writeAsString(content);
  }

  Future<void> _createBarrelFiles(Directory featureDirectory) async {
    final libPath = p.join(featureDirectory.path, 'lib');

    // Domain barrel files
    await _createBarrelFile(
      p.join(libPath, 'domain', 'domain.dart'),
      [
        'entities',
        'repositories',
        'usecases',
        'failures',
        'value_objects',
      ],
    );
    await _createBarrelFile(
      p.join(libPath, 'domain', 'entities', 'entities.dart'),
      [],
    );
    await _createBarrelFile(
      p.join(libPath, 'domain', 'repositories', 'repositories.dart'),
      [],
    );
    await _createBarrelFile(
      p.join(libPath, 'domain', 'usecases', 'usecases.dart'),
      [],
    );
    await _createBarrelFile(
      p.join(libPath, 'domain', 'failures', 'failures.dart'),
      [],
    );
    await _createBarrelFile(
      p.join(libPath, 'domain', 'value_objects', 'value_objects.dart'),
      [],
    );

    // Data barrel files
    await _createBarrelFile(
      p.join(libPath, 'data', 'data.dart'),
      ['datasources', 'models', 'repositories', 'services'],
    );
    await _createBarrelFile(
      p.join(libPath, 'data', 'datasources', 'datasources.dart'),
      [],
    );
    await _createBarrelFile(
      p.join(libPath, 'data', 'models', 'models.dart'),
      [],
    );
    await _createBarrelFile(
      p.join(libPath, 'data', 'repositories', 'repositories.dart'),
      [],
    );
    await _createBarrelFile(
      p.join(libPath, 'data', 'services', 'services.dart'),
      [],
    );

    // Presentation barrel files
    await _createBarrelFile(
      p.join(libPath, 'presentation', 'presentation.dart'),
      ['providers', 'state'],
    );
    await _createBarrelFile(
      p.join(libPath, 'presentation', 'providers', 'providers.dart'),
      [],
    );
    await _createBarrelFile(
      p.join(libPath, 'presentation', 'state', 'state.dart'),
      [],
    );
  }

  Future<void> _createBarrelFile(String filePath, List<String> exports) async {
    final content = StringBuffer();

    for (final export in exports) {
      content.writeln("export '$export/$export.dart';");
    }

    if (exports.isEmpty) {
      content.writeln('// Export your files here');
    }

    final file = File(filePath);
    await file.writeAsString(content.toString());
  }
}

class ToolFailure implements Exception {
  ToolFailure(this.message, {this.exitCode = 1});

  final String message;
  final int exitCode;

  @override
  String toString() => 'ToolFailure(exitCode: $exitCode, message: $message)';
}
