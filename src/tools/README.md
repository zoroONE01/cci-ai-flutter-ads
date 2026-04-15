# Tools

Command-line utilities used by `flutter_base_source` for project automation.

> **Location**: These tools are located in `src/tools/` directory within the monorepo.

## New Project Scaffolding

Use the bundled CLI via Melos or Make to spin up a fresh monorepo project from one of the state-management templates:

### Using Melos

```bash
# Syntax: melos run new <template> <project-directory>

# Generate a BLoC-based starter project in current directory
melos run new bloc my_new_bloc_project

# Generate a Riverpod-based starter project in current directory
melos run new riverpod my_new_riverpod_project
```

### Using Make

```bash
# Syntax: make new <template> <project-directory>

# Generate a BLoC-based starter project
make new bloc my_bloc_app

# Generate a Riverpod-based starter project
make new riverpod my_riverpod_app
```

### Direct Usage

You can also run the tool directly:

```bash
# Basic usage
dart run src/tools/bin/new_project.dart new bloc my_project

# Specify custom destination path
dart run src/tools/bin/new_project.dart new bloc my_project --path ~/Projects

# Override repository URL
dart run src/tools/bin/new_project.dart new bloc my_project --repo https://github.com/user/repo.git

# Verbose output for debugging
dart run src/tools/bin/new_project.dart new bloc my_project -v
```

## Available Options

- `--path <destination-path>` – Specify the destination path for the new project (defaults to current directory)
- `--repo <repository-url>` – Override the template repository URL (defaults to the current repo origin)
- `--git-remote <remote-name>` – Use the specified git remote from the current repo to detect the template repository URL (e.g., `origin_gitlab`, `origin`, `upstream`)
- `--non-interactive` – Non-interactive mode: do not prompt for selection, fail if auto-detection cannot determine a URL
- `-v`, `--verbose` – Display subprocess output for debugging
- `--help` – Show help information

## Supported Templates

- **bloc** – Project template using BLoC state management
- **riverpod** – Project template using Riverpod state management

## How It Works

The tool performs the following steps:

1. **Clone** – Clones the requested template branch from the repository
2. **Detach** – Removes the template `.git` directory to create a clean, independent project
3. **Install** – Runs `melos bootstrap` in the new project to install all dependencies

## Error Handling

The tool provides detailed error messages for common issues:

- Missing or invalid template name
- Target directory already exists
- Git clone failures
- Melos bootstrap failures

If an error occurs during project creation, the tool will automatically clean up any partially created directories.

## Examples

```bash
# Create a new BLoC project in the current directory
melos run new bloc my_app

# Create a new Riverpod project in a specific location
dart run src/tools/bin/new_project.dart new riverpod my_app --path ~/Development

# Create a project with verbose output
melos run new bloc my_app -v

# Create a project from a custom repository
dart run src/tools/bin/new_project.dart new bloc my_app --repo https://github.com/myorg/flutter_template.git

# If you have a GitLab remote you can add it locally:
git remote add origin_gitlab https://gitlab.com/<username>/<repo>.git


# Use a specific git remote (for example if you've added a `origin_gitlab` remote for GitLab)
dart run src/tools/bin/new_project.dart new bloc my_app --git-remote origin_gitlab

# Non-interactive mode (useful in CI): avoid prompts and error if auto-detection fails
dart run src/tools/bin/new_project.dart new bloc my_app --non-interactive --git-remote origin_gitlab
```

## Feature Scaffolding

Create new feature packages with Clean Architecture structure using the `new_feature.dart` tool.

### Usage

#### Using Make (Recommended)

```bash
# Basic usage - creates feature in src/packages/
make feature feature_product

# With custom packages directory
make feature feature_cart --path custom/packages

# With description
make feature feature_payment --description "Payment processing feature"
```

#### Using Melos

```bash
# Basic usage
melos run feature feature_product

# Note: Melos doesn't support passing additional flags like --path or --description
# For advanced options, use the direct method below
```

#### Direct Usage

```bash
# Basic usage
dart run src/tools/bin/new_feature.dart create feature_product

# Specify custom packages directory
dart run src/tools/bin/new_feature.dart create feature_cart --path custom/packages

# Add description
dart run src/tools/bin/new_feature.dart create feature_payment --description "Payment processing feature"

# Verbose output
dart run src/tools/bin/new_feature.dart create feature_profile -v

# Optional parity flags (accepted but not used by this command):
dart run src/tools/bin/new_feature.dart create feature_profile --git-remote origin_gitlab --non-interactive -v
```

### What Gets Created

The tool scaffolds a complete Clean Architecture structure:

```
feature_name/
├── lib/
│   ├── data/
│   │   ├── datasources/
│   │   ├── models/
│   │   ├── repositories/
│   │   ├── services/
│   │   └── data.dart
│   ├── domain/
│   │   ├── entities/
│   │   ├── failures/
│   │   ├── repositories/
│   │   ├── usecases/
│   │   ├── value_objects/
│   │   └── domain.dart
│   ├── presentation/
│   │   ├── providers/
│   │   ├── state/
│   │   └── presentation.dart
│   └── feature_name.dart
├── pubspec.yaml
├── README.md
├── analysis_options.yaml
├── build.yaml
├── CHANGELOG.md
└── LICENSE
```

### Features Included

- **Clean Architecture layers**: Domain, Data, Presentation
- **Pre-configured dependencies**: Riverpod, Freezed, Retrofit, Dio
- **Code generation setup**: build.yaml with Freezed and JSON serialization
- **Barrel files**: Organized exports for each layer
- **Documentation**: README with usage examples

### Feature Naming Rules

- Must start with `feature_` prefix
- Only lowercase letters and underscores allowed
- Examples: `feature_auth`, `feature_product`, `feature_user_profile`

### Next Steps After Creation

1. **Install dependencies**:

   ```bash
   melos bootstrap
   ```

2. **Generate code** (after adding models/providers):

   ```bash
   make build
   # or
   cd src/packages/feature_name
   fvm dart run build_runner build --delete-conflicting-outputs
   ```

3. **Add to your app**:

   ```yaml
   # In your app's pubspec.yaml
   dependencies:
     feature_name:
       path: ../../packages/feature_name
   ```

### Available Options

- `--path <packages-directory>` – Specify packages directory (default: `src/packages`)
- `--description <text>` – Feature description for pubspec.yaml
- `-v`, `--verbose` – Show verbose output
- `--git-remote <remote-name>` – Optional: accepted but not used for this command; provided for parity across tools
- `--non-interactive` – Optional: accepted but not used for this command; provided for parity across tools
- `--help` – Show help information

## App Scaffolding

Create new Flutter apps with Clean Architecture structure using the `new_app.dart` tool.

### Usage

#### Using Make (Recommended)

```bash
# Basic usage - creates app in src/apps/
make app my_app

# With custom organization
make app admin_app --org com.mycompany

# With description
make app customer_app --description "Customer facing application"
```

#### Using Melos

```bash
# Basic usage
melos run app my_app

# Note: For --org or --description options, use the direct method below
```

#### Direct Usage

```bash
# Basic usage
dart run src/tools/bin/new_app.dart create my_app

# Specify organization
dart run src/tools/bin/new_app.dart create admin_app --org com.mycompany

# Add description
dart run src/tools/bin/new_app.dart create customer_app --description "Customer portal"

# All options
dart run src/tools/bin/new_app.dart create my_app \
  --org com.mycompany \
  --path src/apps \
  --description "My awesome app" \
  -v

# Optional parity flags (accepted but not used by this command):
dart run src/tools/bin/new_app.dart create my_app --git-remote origin_gitlab --non-interactive -v
```

### What Gets Created

The tool uses `flutter create` and then customizes the structure:

```
app_name/
├── android/               # Android native code
├── ios/                   # iOS native code
├── lib/
│   ├── features/         # Feature modules
│   │   ├── home/
│   │   └── splash/
│   ├── shared/           # Shared code
│   │   ├── constants/
│   │   ├── providers/
│   │   ├── router/
│   │   ├── utils/
│   │   └── widgets/
│   ├── app.dart          # Root widget
│   └── main.dart         # Entry point
├── pubspec.yaml
├── README.md
├── build.yaml
└── analysis_options.yaml
```

### Features Included

- **Flutter Standard Structure**: Created with `flutter create`
- **Clean Architecture**: Feature-based organization
- **Riverpod**: State management setup
- **GoRouter**: Type-safe navigation
- **Code Generation**: Configured for Riverpod generators
- **Sample Pages**: Home and Splash pages included
- **Build Flavors**: Pre-configured dev, staging, and production flavors for both Android and iOS
- **Environment Configs**: JSON configuration files for each environment

### App Naming Rules

- Must start with a lowercase letter
- Can contain lowercase letters, numbers, and underscores
- **Valid**: `my_app`, `admin_portal`, `app123`
- **Invalid**: `MyApp`, `123app`, `my-app`

### Next Steps After Creation

1. **Update workspace dependencies**:

   ```yaml
   # In pubspec.yaml, update paths to your packages
   dependencies:
     core:
       path: ../../packages/core
     feature_auth:
       path: ../../packages/feature_auth
   ```

2. **Install dependencies**:

   ```bash
   melos bootstrap
   ```

3. **Generate code** (if using Riverpod generators):

   ```bash
   cd src/apps/app_name
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**:

   ```bash
   # Run with specific flavor
   flutter run --flavor dev
   flutter run --flavor staging
   flutter run --flavor production
   ```

### Build Flavors

The app is automatically configured with three build flavors:

#### Android Product Flavors

- **dev**: Development environment
  - Application ID suffix: `.dev`
  - App name suffix: " Dev"
  - Version suffix: `-dev`

- **staging**: Staging environment
  - Application ID suffix: `.staging`
  - App name suffix: " Staging"
  - Version suffix: `-staging`

- **production**: Production environment
  - No suffixes (base configuration)

#### iOS Schemes & Build Configurations

Three schemes are created (dev, staging, production), each with:

- **Debug** configurations for development
- **Release** configurations for production builds
- **Profile** configurations for performance profiling

Each configuration has:

- Unique bundle identifier
- Custom app display name
- Flavor-specific settings via `.xcconfig` files

#### Environment Configuration Files

JSON files are created in the `env/` directory:

- `env.dev.json`: Development API endpoints and settings
- `env.staging.json`: Staging API endpoints and settings
- `env.production.json`: Production API endpoints and settings

#### Building with Flavors

```bash
# Android
flutter build apk --flavor dev
flutter build apk --flavor staging
flutter build apk --flavor production --release

# iOS
flutter build ios --flavor dev
flutter build ios --flavor staging
flutter build ios --flavor production --release

# Run with flavor
flutter run --flavor dev
flutter run --flavor staging -d chrome  # Web with staging
flutter run --flavor production --release  # Production release build
```

### Available Options

- `--path <apps-directory>` – Specify apps directory (default: `src/apps`)
- `--org <organization>` – Organization for package name (default: `com.example`)
- `--description <text>` – App description for pubspec.yaml
- `-v`, `--verbose` – Show verbose output
- `--git-remote <remote-name>` – Optional: accepted but not used for this command; provided for parity across tools
- `--non-interactive` – Optional: accepted but not used for this command; provided for parity across tools
- `--help` – Show help information
