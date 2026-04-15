---
name: use-core-configuration
description: 'Use the core_configuration package for environment config (dev/staging/production), app flavors, and remote config. Use when: setting up environment variables, reading API base URL, checking current flavor, accessing dart-define values, handling configuration exceptions, using Firebase Remote Config.'
argument-hint: 'What configuration feature you need (environment, flavor, remote config)'
user-invocable: true
---

# Core Configuration Package (`package:core_configuration`)

Environment and flavor management for dev/staging/production builds.

**Import:** `import 'package:core_configuration/core_configuration.dart';`

## When to Use

- Accessing environment-specific config (API URL, timeouts, feature flags)
- Checking current app flavor (dev/staging/production)
- Reading compile-time dart-define values
- Initializing app configuration at startup

## File Structure

```
core_configuration/lib/
├── core_configuration.dart              # Barrel export
├── exceptions/
│   └── configuration_exception.dart     # Config-specific errors
├── models/
│   ├── app_flavor.dart                  # Dev/Staging/Production enum
│   └── environment_config.dart          # Singleton config model
└── services/
    └── remote_config_service.dart       # Firebase Remote Config (internal)
```

## API Quick Reference

### AppFlavor Enum

```dart
enum AppFlavor { dev, staging, production }

// Check current flavor
final AppFlavor flavor = EnvironmentConfig.current.flavor;
flavor.isDev;         // true if dev
flavor.isStaging;     // true if staging
flavor.isProduction;  // true if production

// Parse from string
AppFlavor.fromString('dev');        // AppFlavor.dev
AppFlavor.fromString('development'); // AppFlavor.dev
AppFlavor.fromString('staging');     // AppFlavor.staging
AppFlavor.fromString('stg');         // AppFlavor.staging
AppFlavor.fromString('production');  // AppFlavor.production
AppFlavor.fromString('prod');        // AppFlavor.production
```

### EnvironmentConfig

```dart
// Initialize once at app startup (reads dart-define values)
EnvironmentConfig.initialize();

// Access anywhere after initialization
final EnvironmentConfig config = EnvironmentConfig.current;

config.flavor;            // AppFlavor (dev/staging/production)
config.apiBaseUrl;        // String — API base URL
config.appName;           // String — Display name (default: 'Base App')
config.enableLogging;     // bool (default: false)
config.apiTimeout;        // int in seconds (default: 30)
config.enableAnalytics;   // bool (default: true)
config.enableCrashlytics; // bool (default: true)
```

**Dart-define keys** (set via `--dart-define-from-file`):

| Key | Type | Default |
|-----|------|---------|
| `FLAVOR` | String | `'dev'` |
| `apiBaseUrl` | String | `''` |
| `appName` | String | `'Base App'` |
| `enableLogging` | bool | `false` |
| `apiTimeout` | int | `30` |
| `enableAnalytics` | bool | `true` |
| `enableCrashlytics` | bool | `true` |

### ConfigurationException

```dart
throw ConfigurationException(message: 'Something wrong');
throw ConfigurationException.missingKey('API_KEY');
throw ConfigurationException.invalidValue('timeout', '-1');
throw ConfigurationException.remoteConfigFailed('Network unavailable');
```

## Environment Setup

### 1. Create env JSON files

In your app directory (e.g., `src/apps/base_app/env/`):

**env.dev.json:**
```json
{
  "FLAVOR": "dev",
  "apiBaseUrl": "https://dev-api.example.com",
  "appName": "My App Dev",
  "enableLogging": true,
  "apiTimeout": 30,
  "enableAnalytics": false,
  "enableCrashlytics": false
}
```

**env.staging.json / env.production.json:** Same structure with appropriate values.

### 2. Initialize in main.dart

```dart
void main() {
  EnvironmentConfig.initialize();
  
  final DioClient dioClient = DioClient(
    baseUrl: EnvironmentConfig.current.apiBaseUrl,
    connectTimeout: Duration(seconds: EnvironmentConfig.current.apiTimeout),
  );
  
  runApp(const MyApp());
}
```

### 3. Run with flavor

```bash
# Dev
flutter run --dart-define-from-file=env/env.dev.json

# Staging
flutter run --dart-define-from-file=env/env.staging.json

# Production
flutter run --dart-define-from-file=env/env.production.json
```

## Common Patterns

### Conditional Logic by Flavor

```dart
if (EnvironmentConfig.current.flavor.isDev) {
  // Dev-only setup (mock services, debug tools)
}

if (EnvironmentConfig.current.enableLogging) {
  logger.info('App started');
}
```

### DioClient Integration

```dart
final DioClient client = DioClient(
  baseUrl: EnvironmentConfig.current.apiBaseUrl,
  connectTimeout: Duration(seconds: EnvironmentConfig.current.apiTimeout),
  receiveTimeout: Duration(seconds: EnvironmentConfig.current.apiTimeout),
);
```

## Rules

- **ALWAYS** call `EnvironmentConfig.initialize()` before accessing `.current`
- **NEVER** hardcode API URLs — use `EnvironmentConfig.current.apiBaseUrl`
- **NEVER** import this package from `core_domain` (breaks pure domain rule)
- Keep env JSON files in the app directory, not in packages
