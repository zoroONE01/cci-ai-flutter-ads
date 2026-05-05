// ignore_for_file: lines_longer_than_80_chars

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:path/path.dart' as p;

const String toolVersion = '0.1.0';

Future<void> main(List<String> arguments) async {
  final runner = NewAppCommandRunner();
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

class NewAppCommandRunner extends CommandRunner<int> {
  NewAppCommandRunner()
      : super(
          'new_app.dart',
          'Create a new Flutter app with Clean Architecture structure.',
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

    addCommand(NewAppCommand());
  }

  @override
  Future<int> run(Iterable<String> args) async {
    final results = parse(args);

    if (results['version'] == true) {
      stdout.writeln('new_app.dart version: $toolVersion');
      return 0;
    }

    if (results.command == null) {
      throw UsageException('No command specified.', usage);
    }

    final commandExitCode = await runCommand(results);
    return commandExitCode ?? 0;
  }
}

class NewAppCommand extends Command<int> {
  NewAppCommand() {
    argParser
      ..addOption(
        'path',
        help: 'Path to the apps directory (defaults to src/apps).',
        defaultsTo: 'src/apps',
      )
      ..addOption(
        'org',
        help: 'Organization name for package (e.g. com.example).',
        defaultsTo: 'com.example',
      )
      ..addOption(
        'description',
        help: 'App description for pubspec.yaml.',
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
      'Create a new Flutter app with Clean Architecture structure.';

  @override
  String get invocation =>
      'new_app.dart create <app-name> [options] [--git-remote <remote-name>] [--non-interactive]';

  @override
  Future<int> run() async {
    final results = argResults!;
    final positionalArguments = results.rest;

    if (positionalArguments.isEmpty) {
      stderr
        ..writeln('❌ Error: App name is required.')
        ..writeln();
      throw UsageException(
        'Missing required argument: <app-name>',
        usage,
      );
    }

    final appName = positionalArguments.first;
    final appsPath = results['path'] as String;
    final org = results['org'] as String;
    final description = results['description'] as String?;
    final gitRemoteFlag = results['git-remote'] as String?;
    final nonInteractive = results['non-interactive'] == true;
    final verbose = globalResults?['verbose'] == true;

    // Validate app name
    if (!_isValidAppName(appName)) {
      stderr
        ..writeln('❌ Error: Invalid app name "$appName".')
        ..writeln(
          '   App name must contain only lowercase letters, '
          'numbers, and underscores.',
        )
        ..writeln();
      throw ToolFailure('Invalid app name.', exitCode: 64);
    }

    // Determine absolute path
    final appsDirectory = Directory(appsPath).absolute;
    final appDirectory = Directory(p.join(appsDirectory.path, appName));

    if (appDirectory.existsSync()) {
      stderr
        ..writeln('❌ Error: App directory already exists.')
        ..writeln('   Path: ${appDirectory.path}')
        ..writeln();
      throw ToolFailure(
        'App already exists.',
        exitCode: 64,
      );
    }

    stdout
      ..writeln()
      ..writeln('🚀 Creating new Flutter app: $appName')
      ..writeln('   Location: ${appDirectory.path}')
      ..writeln('   Organization: $org')
      ..writeln();

    try {
      if (gitRemoteFlag != null) {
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
      // Create app using flutter create
      await _runFlutterCreate(
        appDirectory.parent,
        appName,
        org,
        verbose: verbose,
      );

      // Customize the structure
      await _customizeAppStructure(
        appDirectory,
        appName,
        description: description,
        verbose: verbose,
      );

      // Setup flavors for Android and iOS
      await _setupFlavors(
        appDirectory,
        appName,
        org,
        verbose: verbose,
      );

      stdout
        ..writeln()
        ..writeln('✅ App created successfully!')
        ..writeln('   Location: ${appDirectory.path}')
        ..writeln()
        ..writeln('✨ Flavors configured:')
        ..writeln('   • dev (development environment)')
        ..writeln('   • staging (staging environment)')
        ..writeln('   • production (production environment)')
        ..writeln()
        ..writeln('Next steps:')
        ..writeln('   1. Update pubspec.yaml with your workspace packages')
        ..writeln('   2. Run: melos bootstrap')
        ..writeln('   3. Run with flavor: flutter run --flavor dev')
        ..writeln()
        ..writeln('Available commands:')
        ..writeln('   flutter run --flavor dev')
        ..writeln('   flutter run --flavor staging')
        ..writeln('   flutter run --flavor production')
        ..writeln('   flutter build apk --flavor production')
        ..writeln();

      return 0;
    } on Exception catch (e) {
      stderr
        ..writeln()
        ..writeln('❌ App creation failed.')
        ..writeln('   Error: $e')
        ..writeln();

      // Cleanup on failure
      if (appDirectory.existsSync()) {
        stdout.writeln('🧹 Cleaning up...');
        try {
          await appDirectory.delete(recursive: true);
          stdout.writeln('   Removed partial installation.');
        } on Exception catch (_) {
          stderr
            ..writeln('⚠️  Warning: Could not clean up directory.')
            ..writeln('   Please manually remove: ${appDirectory.path}');
        }
      }

      rethrow;
    }
  }

  bool _isValidAppName(String name) =>
      RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(name);

  Future<void> _runFlutterCreate(
    Directory parentDirectory,
    String appName,
    String org, {
    required bool verbose,
  }) async {
    stdout.writeln('📱 Running flutter create...');

    // Use fvm flutter if available, otherwise use flutter
    final useFvm = await _shouldUseFvm();

    final executable = useFvm ? 'fvm' : 'flutter';
    final baseArgs = useFvm ? ['flutter'] : <String>[];

    final allArgs = <String>[
      ...baseArgs,
      'create',
      '--org',
      org,
      '--project-name',
      appName,
      '--platforms',
      'android,ios',
      appName,
    ];

    if (verbose) {
      stdout.writeln(
        '[verbose] $executable ${allArgs.join(' ')} '
        '(cwd: ${parentDirectory.path})',
      );
    }

    final result = await Process.run(
      executable,
      allArgs,
      workingDirectory: parentDirectory.path,
      runInShell: true,
    );

    if (verbose) {
      final stdoutText = _coerceProcessOutput(result.stdout);
      final stderrText = _coerceProcessOutput(result.stderr);
      if (stdoutText.isNotEmpty) {
        stdout.write(stdoutText);
      }
      if (stderrText.isNotEmpty) {
        stdout.write(stderrText);
      }
    }

    if (result.exitCode != 0) {
      stderr
        ..writeln()
        ..writeln('❌ Failed to create Flutter app.')
        ..writeln('   Exit code: ${result.exitCode}')
        ..writeln();
      throw ToolFailure(
        'Flutter create operation failed.',
        exitCode: result.exitCode,
      );
    }

    stdout.writeln('   ✓ Flutter app created');
  }

  Future<void> _customizeAppStructure(
    Directory appDirectory,
    String appName, {
    required bool verbose,
    String? description,
  }) async {
    stdout
      ..writeln()
      ..writeln('🔧 Customizing app structure...');

    final libPath = p.join(appDirectory.path, 'lib');

    // Create feature structure
    final directories = <String>[
      p.join(libPath, 'features', 'home', 'presentation'),
      p.join(libPath, 'features', 'splash', 'presentation'),
      p.join(libPath, 'shared', 'constants'),
      p.join(libPath, 'shared', 'providers'),
      p.join(libPath, 'shared', 'router'),
      p.join(libPath, 'shared', 'utils'),
      p.join(libPath, 'shared', 'widgets'),
    ];

    for (final dirPath in directories) {
      final dir = Directory(dirPath);
      await dir.create(recursive: true);
      if (verbose) {
        stdout.writeln('   ✓ Created: $dirPath');
      }
    }

    // Update pubspec.yaml
    await _updatePubspecYaml(appDirectory, appName, description);

    // Create custom files
    await _createMainDart(appDirectory, appName);
    await _createAppDart(appDirectory, appName);
    await _createAppInitializer(appDirectory);
    await _createRouterProvider(appDirectory);
    await _createCoreProviders(appDirectory);
    await _createAppConstants(appDirectory, appName);
    await _createSharedBarrel(appDirectory);
    await _createHomePage(appDirectory);
    await _createSplashPage(appDirectory);
    await _createBuildYaml(appDirectory);
    await _updateReadme(appDirectory, appName, description);

    // Remove default test file and main.dart content
    final testFile =
        File(p.join(appDirectory.path, 'test', 'widget_test.dart'));
    if (testFile.existsSync()) {
      await testFile.delete();
    }

    stdout.writeln('   ✓ App structure customized');
  }

  Future<void> _updatePubspecYaml(
    Directory appDirectory,
    String appName,
    String? description,
  ) async {
    final descriptionText =
        description ?? 'A Flutter application built with Clean Architecture';

    final content = '''
name: $appName
description: "$descriptionText"
publish_to: "none"
version: 0.1.0

environment:
  sdk: ">=3.0.0 <4.0.0"

dependencies:
  flutter:
    sdk: flutter

  # Workspace packages - Update paths as needed
  core:
    path: ../../packages/core
  core_domain:
    path: ../../packages/core_domain
  core_design_system:
    path: ../../packages/core_design_system
  core_configuration:
    path: ../../packages/core_configuration
  # Add other workspace packages as needed

  # State Management & Dependency Injection
  flutter_riverpod: ^3.0.3
  riverpod_annotation: ^3.0.3

  # Navigation
  go_router: ^17.0.0

  # Utilities
  equatable: ^2.0.7
  freezed_annotation: ^3.1.0
  json_annotation: ^4.9.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  build_runner: ^2.6.0
  riverpod_generator: ^3.0.3
  freezed: ^3.2.3
  json_serializable: ^6.11.1

flutter:
  uses-material-design: true
''';

    final file = File(p.join(appDirectory.path, 'pubspec.yaml'));
    await file.writeAsString(content);
  }

  Future<void> _createMainDart(Directory appDirectory, String appName) async {
    final content = '''
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:$appName/app.dart';
import 'package:$appName/shared/utils/app_initializer.dart';

Future<void> main() async {
  await AppInitializer.initialize();

  runApp(
    const ProviderScope(
      child: App(),
    ),
  );
}
''';

    final file = File(p.join(appDirectory.path, 'lib', 'main.dart'));
    await file.writeAsString(content);
  }

  Future<void> _createAppDart(Directory appDirectory, String appName) async {
    final content = '''
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:$appName/shared/router/router_provider.dart';

/// Root application widget with Riverpod integration
class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: '${_toTitleCase(appName)}',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      routerConfig: router,
    );
  }
}
''';

    final file = File(p.join(appDirectory.path, 'lib', 'app.dart'));
    await file.writeAsString(content);
  }

  Future<void> _createAppInitializer(Directory appDirectory) async {
    const content = '''
import 'package:flutter/material.dart';

/// Handles app-level initialization tasks
class AppInitializer {
  AppInitializer._();

  /// Initialize the app before runApp is called
  static Future<void> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Initialize services here
    // Examples:
    // - Firebase
    // - Local storage
    // - Push notifications
    // - Dependency injection
  }
}
''';

    final file = File(
      p.join(
        appDirectory.path,
        'lib',
        'shared',
        'utils',
        'app_initializer.dart',
      ),
    );
    await file.writeAsString(content);
  }

  Future<void> _createRouterProvider(Directory appDirectory) async {
    const content = '''
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter/material.dart';
import '../features/home/presentation/home_page.dart';
import '../features/splash/presentation/splash_page.dart';

part 'router_provider.g.dart';

@riverpod
GoRouter router(Ref ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomePage(),
      ),
    ],
  );
}
''';

    final file = File(
      p.join(
        appDirectory.path,
        'lib',
        'shared',
        'router',
        'router_provider.dart',
      ),
    );
    await file.writeAsString(content);
  }

  Future<void> _createCoreProviders(Directory appDirectory) async {
    const content = '''
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'core_providers.g.dart';

// Add your core providers here
// Examples:
// - API client
// - Local storage
// - Authentication state
// - etc.
''';

    final file = File(
      p.join(
        appDirectory.path,
        'lib',
        'shared',
        'providers',
        'core_providers.dart',
      ),
    );
    await file.writeAsString(content);
  }

  Future<void> _createAppConstants(
    Directory appDirectory,
    String appName,
  ) async {
    final content = '''
/// Application-wide constants
class AppConstants {
  AppConstants._();

  static const String appName = '${_toTitleCase(appName)}';
  static const String appVersion = '0.1.0';

  // Add your constants here
}
''';

    final file = File(
      p.join(
        appDirectory.path,
        'lib',
        'shared',
        'constants',
        'app_constants.dart',
      ),
    );
    await file.writeAsString(content);
  }

  Future<void> _createSharedBarrel(Directory appDirectory) async {
    const content = '''
export 'constants/app_constants.dart';
export 'providers/core_providers.dart';
export 'router/router_provider.dart';
export 'utils/app_initializer.dart';
''';

    final file =
        File(p.join(appDirectory.path, 'lib', 'shared', 'shared.dart'));
    await file.writeAsString(content);
  }

  Future<void> _createHomePage(Directory appDirectory) async {
    const content = '''
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.flutter_dash,
              size: 100,
              color: Colors.blue,
            ),
            SizedBox(height: 24),
            Text(
              'Welcome to your new Flutter app!',
              style: TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
''';

    final file = File(
      p.join(
        appDirectory.path,
        'lib',
        'features',
        'home',
        'presentation',
        'home_page.dart',
      ),
    );
    await file.writeAsString(content);
  }

  Future<void> _createSplashPage(Directory appDirectory) async {
    const content = '''
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _navigateToHome();
  }

  Future<void> _navigateToHome() async {
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FlutterLogo(size: 100),
            SizedBox(height: 24),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
''';

    final file = File(
      p.join(
        appDirectory.path,
        'lib',
        'features',
        'splash',
        'presentation',
        'splash_page.dart',
      ),
    );
    await file.writeAsString(content);
  }

  Future<void> _createBuildYaml(Directory appDirectory) async {
    const content = r'''
targets:
  $default:
    builders:
      riverpod_generator:
        options:
          # Generate providers in separate files
          generate_for:
            - lib/**/*_provider.dart
            - lib/**/*_providers.dart
''';

    final file = File(p.join(appDirectory.path, 'build.yaml'));
    await file.writeAsString(content);
  }

  Future<void> _updateReadme(
    Directory appDirectory,
    String appName,
    String? description,
  ) async {
    final appTitle = _toTitleCase(appName);
    final descriptionText =
        description ?? 'A Flutter application built with Clean Architecture';

    final content = '''
# $appTitle

$descriptionText

## Features

- ✅ Clean Architecture
- ✅ Riverpod State Management
- ✅ GoRouter Navigation
- ✅ Modular Design

## Getting Started

### 1. Install Dependencies

From the monorepo root:

```bash
melos bootstrap
```

### 2. Generate Code

```bash
cd src/apps/$appName
flutter pub run build_runner build --delete-conflicting-outputs
```

### 3. Run the App

```bash
flutter run
```

## Project Structure

```
lib/
├── features/          # Feature modules
│   ├── home/
│   └── splash/
├── shared/            # Shared code
│   ├── constants/     # App constants
│   ├── providers/     # Riverpod providers
│   ├── router/        # Navigation
│   ├── utils/         # Utilities
│   └── widgets/       # Reusable widgets
├── app.dart           # Root widget
└── main.dart          # App entry point
env/                   # Environment configurations
├── env.dev.json
├── env.staging.json
└── env.production.json
```

## Build Flavors

This app is configured with three flavors for different environments:

### Android Flavors

- **dev**: Development environment
  - Application ID: `{org}.{appName}.dev`
  - App Name: "{AppTitle} Dev"
  
- **staging**: Staging environment
  - Application ID: `{org}.{appName}.staging`
  - App Name: "{AppTitle} Staging"
  
- **production**: Production environment
  - Application ID: `{org}.{appName}`
  - App Name: "{AppTitle}"

### iOS Schemes

- **dev**: Development scheme with Debug-Dev, Release-Dev, Profile-Dev configurations
- **staging**: Staging scheme with Debug-Staging, Release-Staging, Profile-Staging configurations
- **production**: Production scheme with Debug-Production, Release-Production, Profile-Production configurations

### Running with Flavors

```bash
# Development
flutter run --flavor dev

# Staging
flutter run --flavor staging

# Production
flutter run --flavor production
```

### Building with Flavors

```bash
# Android
flutter build apk --flavor dev
flutter build apk --flavor staging
flutter build apk --flavor production

# iOS
flutter build ios --flavor dev
flutter build ios --flavor staging
flutter build ios --flavor production
```

## Adding Features

1. Create a new folder under `lib/features/`
2. Add your feature modules (presentation, providers, etc.)
3. Update the router in `shared/router/router_provider.dart`

## Dependencies

Update `pubspec.yaml` to add workspace packages you need:

```yaml
dependencies:
  core:
    path: ../../packages/core
  feature_auth:
    path: ../../packages/feature_auth
  # Add more as needed
```

## License

Part of the Flutter Base Source monorepo.
''';

    final file = File(p.join(appDirectory.path, 'README.md'));
    await file.writeAsString(content);
  }

  String _toTitleCase(String text) => text
      .split('_')
      .map(
        (word) => word.isEmpty
            ? ''
            : word[0].toUpperCase() + word.substring(1).toLowerCase(),
      )
      .join(' ');

  Future<void> _setupFlavors(
    Directory appDirectory,
    String appName,
    String org, {
    required bool verbose,
  }) async {
    stdout
      ..writeln()
      ..writeln('🎨 Setting up build flavors...');

    await _setupAndroidFlavors(appDirectory, appName, org, verbose: verbose);
    await _setupIOSFlavors(appDirectory, appName, org, verbose: verbose);

    stdout.writeln('   ✓ Flavors configured');
  }

  Future<void> _setupAndroidFlavors(
    Directory appDirectory,
    String appName,
    String org, {
    required bool verbose,
  }) async {
    final appTitle = _toTitleCase(appName);
    final applicationId = '$org.$appName';

    // Update build.gradle.kts
    final buildGradlePath = p.join(
      appDirectory.path,
      'android',
      'app',
      'build.gradle.kts',
    );
    final buildGradleFile = File(buildGradlePath);

    if (!buildGradleFile.existsSync()) {
      if (verbose) {
        stdout.writeln('   ⚠ Android build.gradle.kts not found, skipping...');
      }
      return;
    }

    var content = await buildGradleFile.readAsString();

    // Replace namespace
    content = content.replaceAll(
      'namespace = "com.example.$appName"',
      'namespace = "$applicationId"',
    );

    // Replace applicationId in defaultConfig
    content = content.replaceAll(
      RegExp(r'applicationId\s*=\s*"[^"]*"'),
      'applicationId = "$applicationId"',
    );

    // Add flavor dimensions and product flavors after defaultConfig
    final defaultConfigEnd =
        content.indexOf('}', content.indexOf('defaultConfig'));
    if (defaultConfigEnd != -1) {
      final insertPosition = defaultConfigEnd + 1;

      final flavorConfig = '''

    flavorDimensions += "environment"
    
    productFlavors {
        create("dev") {
            dimension = "environment"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            resValue("string", "app_name", "$appTitle Dev")
        }
        
        create("staging") {
            dimension = "environment"
            applicationIdSuffix = ".staging"
            versionNameSuffix = "-staging"
            resValue("string", "app_name", "$appTitle Staging")
        }
        
        create("production") {
            dimension = "environment"
            resValue("string", "app_name", "$appTitle")
        }
    }
''';

      content = content.substring(0, insertPosition) +
          flavorConfig +
          content.substring(insertPosition);
    }

    await buildGradleFile.writeAsString(content);

    if (verbose) {
      stdout.writeln('   ✓ Android flavors configured');
    }
  }

  Future<void> _setupIOSFlavors(
    Directory appDirectory,
    String appName,
    String org, {
    required bool verbose,
  }) async {
    final appTitle = _toTitleCase(appName);
    final bundleId = '$org.$appName';
    final iosPath = p.join(appDirectory.path, 'ios');

    // Create xcconfig files for each flavor and build configuration
    final configs = {
      'Debug-Dev': {
        'bundleId': '$bundleId.dev',
        'appName': '$appTitle Dev',
        'flavor': 'dev',
      },
      'Debug-Staging': {
        'bundleId': '$bundleId.staging',
        'appName': '$appTitle Staging',
        'flavor': 'staging',
      },
      'Debug-Production': {
        'bundleId': bundleId,
        'appName': appTitle,
        'flavor': 'production',
      },
      'Release-Dev': {
        'bundleId': '$bundleId.dev',
        'appName': '$appTitle Dev',
        'flavor': 'dev',
      },
      'Release-Staging': {
        'bundleId': '$bundleId.staging',
        'appName': '$appTitle Staging',
        'flavor': 'staging',
      },
      'Release-Production': {
        'bundleId': bundleId,
        'appName': appTitle,
        'flavor': 'production',
      },
      'Profile-Dev': {
        'bundleId': '$bundleId.dev',
        'appName': '$appTitle Dev',
        'flavor': 'dev',
      },
      'Profile-Staging': {
        'bundleId': '$bundleId.staging',
        'appName': '$appTitle Staging',
        'flavor': 'staging',
      },
      'Profile-Production': {
        'bundleId': bundleId,
        'appName': appTitle,
        'flavor': 'production',
      },
    };

    for (final entry in configs.entries) {
      final configName = entry.key;
      final settings = entry.value;

      final content = '''
#include? "Pods/Target Support Files/Pods-Runner/Pods-Runner.${configName.toLowerCase().replaceAll('-', '-')}.xcconfig"
#include "Flutter/Generated.xcconfig"

// ${settings['appName']} - $configName
PRODUCT_BUNDLE_IDENTIFIER = ${settings['bundleId']}
APP_DISPLAY_NAME = ${settings['appName']}
FLUTTER_FLAVOR = ${settings['flavor']}
''';

      final configFile = File(p.join(iosPath, '$configName.xcconfig'));
      await configFile.writeAsString(content);
    }

    // Create schemes
    final schemesPath = p.join(
      iosPath,
      'Runner.xcodeproj',
      'xcshareddata',
      'xcschemes',
    );
    await Directory(schemesPath).create(recursive: true);

    final flavors = ['dev', 'staging', 'production'];
    for (final flavor in flavors) {
      final flavorCapitalized = flavor[0].toUpperCase() + flavor.substring(1);
      final schemeContent = '''
<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "1620"
   version = "1.7">
   <BuildAction
      parallelizeBuildables = "YES"
      buildImplicitDependencies = "YES"
      buildArchitectures = "Automatic">
      <BuildActionEntries>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "YES"
            buildForProfiling = "YES"
            buildForArchiving = "YES"
            buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "97C146ED1CF9000F007C117D"
               BuildableName = "Runner.app"
               BlueprintName = "Runner"
               ReferencedContainer = "container:Runner.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction
      buildConfiguration = "Debug-$flavorCapitalized"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      customLLDBInitFile = "\$(SRCROOT)/Flutter/ephemeral/flutter_lldbinit"
      shouldUseLaunchSchemeArgsEnv = "YES"
      shouldAutocreateTestPlan = "YES">
   </TestAction>
   <LaunchAction
      buildConfiguration = "Debug-$flavorCapitalized"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      customLLDBInitFile = "\$(SRCROOT)/Flutter/ephemeral/flutter_lldbinit"
      launchStyle = "0"
      useCustomWorkingDirectory = "NO"
      ignoresPersistentStateOnLaunch = "NO"
      debugDocumentVersioning = "YES"
      debugServiceExtension = "internal"
      allowLocationSimulation = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "97C146ED1CF9000F007C117D"
            BuildableName = "Runner.app"
            BlueprintName = "Runner"
            ReferencedContainer = "container:Runner.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction
      buildConfiguration = "Profile-$flavorCapitalized"
      shouldUseLaunchSchemeArgsEnv = "YES"
      savedToolIdentifier = ""
      useCustomWorkingDirectory = "NO"
      debugDocumentVersioning = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "97C146ED1CF9000F007C117D"
            BuildableName = "Runner.app"
            BlueprintName = "Runner"
            ReferencedContainer = "container:Runner.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction
      buildConfiguration = "Debug-$flavorCapitalized">
   </AnalyzeAction>
   <ArchiveAction
      buildConfiguration = "Release-$flavorCapitalized"
      revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
''';

      final schemeFile = File(p.join(schemesPath, '$flavor.xcscheme'));
      await schemeFile.writeAsString(schemeContent);
    }

    // Create environment configuration files
    final envPath = p.join(appDirectory.path, 'env');
    await Directory(envPath).create(recursive: true);

    final envConfigs = {
      'env.dev.json': {
        'environment': 'development',
        'apiBaseUrl': 'https://dev-api.example.com',
        'enableLogging': true,
      },
      'env.staging.json': {
        'environment': 'staging',
        'apiBaseUrl': 'https://staging-api.example.com',
        'enableLogging': true,
      },
      'env.production.json': {
        'environment': 'production',
        'apiBaseUrl': 'https://api.example.com',
        'enableLogging': false,
      },
    };

    for (final entry in envConfigs.entries) {
      final fileName = entry.key;
      final config = entry.value;

      final content = '''
{
  "environment": "${config['environment']}",
  "apiBaseUrl": "${config['apiBaseUrl']}",
  "enableLogging": ${config['enableLogging']}
}
''';

      final envFile = File(p.join(envPath, fileName));
      await envFile.writeAsString(content);
    }

    if (verbose) {
      stdout
        ..writeln('   ✓ iOS flavors configured')
        ..writeln('   ✓ iOS schemes created (dev, staging, production)')
        ..writeln('   ✓ Environment config files created');
    }
  }

  Future<bool> _shouldUseFvm() async {
    // Try to use fvm flutter first
    try {
      final fvmCheck = await Process.run(
        'which',
        ['fvm'],
        runInShell: true,
      );
      return fvmCheck.exitCode == 0;
    } on Exception catch (_) {
      return false;
    }
  }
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
