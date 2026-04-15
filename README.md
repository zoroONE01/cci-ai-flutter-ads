# Flutter Base Source

A Flutter monorepo project managed with [Melos](https://melos.invertase.dev/).

## 📁 Project Structure

```
flutter_base_source/
├── src/
│   ├── apps/
│   │   └── base_app/                # Main Flutter application
│   ├── packages/                # Shared packages
│   │   ├── core/                # Infrastructure layer (network, storage, utils)
│   │   ├── core_domain/         # Domain layer (entities, use cases, failures)
│   │   ├── core_configuration/  # Environment configuration & flavors
│   │   ├── core_design_system/  # UI components and theming
│   │   ├── core_firebase/       # Firebase integration layer
│   │   ├── core_localization/   # Internationalization and localization support
│   │   └── feature_auth/        # Authentication feature module
│   └── tools/                   # CLI utilities for project automation
│       ├── bin/
│       │   ├── new_project.dart # Project scaffolding tool
│       │   ├── new_feature.dart # Feature package scaffolding
│       │   └── new_app.dart     # App scaffolding tool
│       └── README.md            # Tools documentation
├── melos.yaml                   # Melos configuration
├── Makefile                     # Automation scripts
└── README.md
```

## � Build Flavors & Configurations

This project supports multiple build flavors and configurations for different environments (development, staging, production) on both Android and iOS platforms.

### Android Product Flavors

The Android app uses product flavors to create separate APKs for different environments:

- **dev**: Development environment with debug features enabled
  - Application ID: `com.example.base_app.dev`
  - App Name: "Base App Dev"
  - Version Suffix: "-dev"

- **staging**: Staging environment for testing
  - Application ID: `com.example.base_app.staging`
  - App Name: "Base App Staging"
  - Version Suffix: "-staging"

- **production**: Production environment
  - Application ID: `com.example.base_app`
  - App Name: "Base App"
  - No version suffix

#### Building Android Flavors

```bash
# Build specific flavor
flutter build apk --flavor dev
flutter build apk --flavor staging
flutter build apk --flavor production

# Run specific flavor
flutter run --flavor dev
flutter run --flavor staging
flutter run --flavor production
```

### iOS Schemes & Build Configurations

The iOS app uses Xcode schemes and build configurations for environment management:

#### Schemes

- **dev**: Development scheme using debug configurations
- **staging**: Staging scheme for testing
- **production**: Production scheme for release

#### Build Configurations

Each scheme uses specific build configurations:

- **Debug-Dev**: Debug build for development
- **Debug-Staging**: Debug build for staging
- **Debug-Production**: Debug build for production
- **Release-Dev**: Release build for development
- **Release-Staging**: Release build for staging
- **Release-Production**: Release build for production
- **Profile-Dev**: Profiling build for development
- **Profile-Staging**: Profiling build for staging
- **Profile-Production**: Profiling build for production

#### iOS Configuration Files

Each build configuration uses corresponding `.xcconfig` files:

- `Debug-Dev.xcconfig`: Bundle ID `com.example.baseApp.dev`, App Name "Base App Dev"
- `Debug-Staging.xcconfig`: Bundle ID `com.example.baseApp.staging`, App Name "Base App Staging"
- `Debug-Production.xcconfig`: Bundle ID `com.example.baseApp`, App Name "Base App"
- Similar patterns for Release and Profile configurations

#### Building iOS Schemes

```bash
# Build specific scheme
flutter build ios --flavor dev
flutter build ios --flavor staging
flutter build ios --flavor production

# Run specific scheme
flutter run --flavor dev
flutter run --flavor staging
flutter run --flavor production
```

#### Xcode Usage

Open `ios/Runner.xcworkspace` in Xcode and select the desired scheme from the toolbar to build and run different environments.

## �🚀 Getting Started

### Prerequisites

- Flutter SDK (>=3.5.4)
- Dart SDK (>=3.5.4)
- [Melos](https://pub.dev/packages/melos) - Install globally:

  ```bash
  dart pub global activate melos
  ```

### Setup

1. Clone the repository:

   ```bash
   git clone <repository-url>
   cd flutter_base_source
   ```

2. Bootstrap the project (install dependencies for all packages):

   ```bash
   make setup
   # or
   melos bootstrap
   ```

## 🆕 Creating New Projects

This monorepo includes a CLI tool to scaffold new Flutter projects from state management templates.

> 📖 **Detailed documentation**: See [src/tools/README.md](src/tools/README.md) for comprehensive usage guide.

### Using Make

```bash
# Create a BLoC-based project in current directory
make new bloc my_app

# Create a Riverpod-based project in current directory  
make new riverpod my_app

# Create project in custom location
make new bloc my_app --path ~/Projects
```

### Using Melos

```bash
# Basic usage
melos run new bloc my_app

# With custom destination path
melos run new bloc my_app --path ~/Development
```

### Direct Usage

```bash
# Full control with all options
dart run src/tools/bin/new_project.dart new bloc my_app --path ~/Projects --repo https://github.com/user/repo.git -v

# Use a specific git remote (for example if you've added a `origin_gitlab` remote for GitLab)
dart run src/tools/bin/new_project.dart new bloc my_app --git-remote origin_gitlab

# Non-interactive mode (useful in CI): avoid prompts and error if auto-detection fails
dart run src/tools/bin/new_project.dart new bloc my_app --non-interactive --git-remote origin_gitlab
```

### Available Templates

- **bloc** - Project template using BLoC state management pattern
- **riverpod** - Project template using Riverpod state management

### Options

- `--path <destination>` - Custom destination path (defaults to current directory)
- `--repo <url>` - Override template repository URL (defaults to current repo)
- `-v, --verbose` - Show detailed subprocess output
- `--git-remote <remote-name>` - Use a specific git remote to detect the template repository URL (e.g., `origin_gitlab`)
- `--non-interactive` - Do not prompt for interactive selection; fail if detection fails

## Add a GitLab remote locally (optional)

git remote add origin_gitlab <https://gitlab.com/><username>/<repo>.git

### What happens under the hood

1. **Clone** - Clones the template branch from the repository
2. **Detach** - Removes `.git` directory to create independent project  
3. **Install** - Runs `melos bootstrap` to install dependencies

The tool provides detailed error messages and automatically cleans up on failure.

### Apps

- **base_app** - The main Flutter application following Clean Architecture

### Packages

#### Infrastructure & Core

- **core** - Infrastructure layer with networking (DioClient), storage (LocalStorage, SecureStorage), utilities, extensions, and logging
- **core_domain** - Domain layer with business logic patterns: `Either<Failure, Success>`, `UseCase`, `ValueObject`, `Entity`, and base failures
- **core_firebase** - Firebase integration: Authentication, Analytics, Crashlytics, Messaging, and Firestore
- **core_configuration** - Environment management (dev/staging/production) and flavor support for different build configurations

#### UI & Design

- **core_design_system** - Reusable UI components, design tokens (spacing, colors, typography), theming, and responsive utilities
- **core_localization** - Internationalization and localization support for the application

## 🛠️ Available Commands

### Using Make (Recommended)

```bash
make help              # Show all available commands
make setup            # Setup project from scratch
make bootstrap        # Bootstrap the project with melos
make clean            # Clean all packages
make get              # Get dependencies for all packages
make analyze          # Run analyzer on all packages
make format           # Format code in all packages
make lint             # Run linter on all packages
make test             # Run tests in all packages
make test-coverage    # Run tests with coverage
make build            # Run build_runner in packages
make run-main         # Run the main app
make check            # Run all checks (format, analyze, test)
make fix              # Fix formatting and linting issues

# Project creation
make new bloc my_app                    # Create BLoC project in current dir
make new riverpod my_app               # Create Riverpod project in current dir
make new bloc my_app --path ~/Projects # Create project in custom location
```

### Using Melos Directly

```bash
# Bootstrap
melos bootstrap

# Run scripts
melos run analyze
melos run format
melos run test
melos run build

# Create new projects
melos run new bloc my_app
melos run new riverpod my_app --path ~/Projects

# Execute commands in all packages
melos exec -- flutter pub get
melos exec -- flutter clean

# Execute in specific package
melos exec --scope=core -- flutter test
```

## 🧪 Testing

Run tests for all packages:

```bash
make test
```

Run tests with coverage:

```bash
make test-coverage
```

## 🎨 Code Quality

Check code formatting:

```bash
make format-check
```

Format code:

```bash
make format
```

Run analyzer:

```bash
make analyze
```

Fix lint issues:

```bash
make lint-fix
```

Run all checks at once:

```bash
make check
```

## 🏗️ Building

Run build_runner for code generation:

```bash
make build
```

Watch for changes:

```bash
make watch
```

## 📱 Running Apps

Run the main app:

```bash
make run-main
```

## 💡 Package Usage Examples

### Configuration

```dart
import 'package:core_configuration/core_configuration.dart';

// Initialize app flavor
AppFlavor.initialize(AppFlavor.development);

// Access current flavor
final flavor = AppFlavor.current;
print(flavor.name); // 'development'

// Use environment config
final config = EnvironmentConfig(
  apiBaseUrl: 'https://api.example.com',
  enableLogging: true,
);
print(config.apiBaseUrl);
```

Add a GitLab remote locally (optional):

```bash
git remote add origin_gitlab https://gitlab.com/<username>/<repo>.git
```

```dart
import 'package:core_firebase/core_firebase.dart';

// Analytics
final analytics = FirebaseAnalyticsService();
await analytics.logEvent(
  name: 'user_action',
  parameters: {'action': 'button_click'},
);

// Crashlytics
final crashlytics = FirebaseCrashlyticsService();
await crashlytics.recordError(error, stackTrace);

// Messaging
final messaging = FirebaseMessagingService();
await messaging.initialize();
```

## 🔄 Workflow

### Adding a new package

1. Create the package in appropriate directory:

   ```bash
   cd src/packages
   flutter create --template=package your_package_name
   ```

2. Bootstrap to link all packages:

   ```bash
   make bootstrap
   ```

### Adding dependencies between packages

In your package's `pubspec.yaml`:

```yaml
dependencies:
  core:
    path: ../../packages/core
  core_domain:
    path: ../../packages/core_domain
```

Then run:

```bash
make bootstrap
```

## 🔧 Troubleshooting

If you encounter issues:

1. Clean and rebuild:

   ```bash
   make rebuild
   ```

2. Check Flutter installation:

   ```bash
   make doctor
   ```

## 📝 Contributing

1. Create a feature branch
2. Make your changes
3. Run `make check` to ensure code quality
4. Commit your changes
5. Create a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.
