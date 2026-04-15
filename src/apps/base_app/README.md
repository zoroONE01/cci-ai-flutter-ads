# Base App

Base Flutter application template following Clean Architecture principles with environment configuration support.

## Features

- ✅ **Clean Architecture** - Clear separation of concerns with domain, data, and presentation layers
- ✅ **Environment Configuration** - Support for dev, staging, and production environments
- ✅ **Dependency Injection** - Using GetIt for service locator pattern
- ✅ **Navigation** - GoRouter for type-safe routing
- ✅ **Modular Design** - Built with reusable workspace packages
- ✅ **Design System** - Consistent UI with AppSpacing constants
- ✅ **Error Handling** - Either monad for type-safe error handling
- ✅ **Storage Services** - Both secure and local storage ready

## Quick Start

### 1. Setup Environment Files

Copy the example environment file for each flavor:

```bash
cd src/apps/base_app
cp .env.example .env.dev
cp .env.example .env.staging
cp .env.example .env.production
```

Edit each `.env.*` file with your configuration (see [Environment Guide](docs/ENVIRONMENT.md)).

### 2. Install Dependencies

From the monorepo root:

```bash
make bootstrap
```

### 3. Run the App

**Using VS Code:**

- Open the Run and Debug panel (⇧⌘D)
- Select "Base App Dev (Debug)"
- Press F5 or click "Start Debugging"

**Using Terminal:**

```bash
# Development
flutter run -t lib/main_dev.dart

# Staging
flutter run -t lib/main_staging.dart

# Production
flutter run -t lib/main_production.dart
```

## Architecture

This app follows **Clean Architecture** with three main layers:

### Domain Layer (core_domain package)

- Pure business logic
- No Flutter/infrastructure dependencies
- Contains: Entities, Value Objects, Use Cases, Failures

### Data Layer (core package)

- Repository implementations
- Data sources (API, local storage)
- DTOs and mappers

### Presentation Layer (this app)

- UI widgets and pages
- State management (manual state with StatefulWidget)
- Routing and navigation

## Adding New Features

### 1. Add a Use Case

```dart
// In your feature package
class MyUseCase implements UseCase<Result, Params> {
  final MyRepository _repository;
  
  MyUseCase(this._repository);
  
  @override
  Future<Either<Failure, Result>> call(Params params) async {
    return await _repository.doSomething(params);
  }
}
```

### 2. Register in DI

```dart
// lib/core/di/injection.dart
void _registerUseCases() {
  getIt.registerFactory<MyUseCase>(
    () => MyUseCase(getIt<MyRepository>()),
  );
}
```

### 3. Use in UI

```dart
class MyPage extends StatefulWidget {
  const MyPage({super.key});
  
  @override
  State<MyPage> createState() => _MyPageState();
}

class _MyPageState extends State<MyPage> {
  final MyUseCase _useCase = getIt<MyUseCase>();
  
  Future<void> _performAction() async {
    final result = await _useCase(params);
    
    result.fold(
      (failure) => // Handle error,
      (success) => // Handle success,
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ... UI
    );
  }
}
```

## Design System

All spacing values use constants from `design_system` package:

```dart
// Spacing
AppSpacing.xs    // 8
AppSpacing.sm    // 12
AppSpacing.md    // 16
AppSpacing.lg    // 24
AppSpacing.xl    // 32

// Border radius
AppSpacing.radiusSm  // 8
AppSpacing.radiusMd  // 12
AppSpacing.radiusLg  // 16

// Icons
AppSpacing.iconSm    // 20
AppSpacing.iconMd    // 24
AppSpacing.iconLg    // 32
```

## Navigation

Add new routes in `lib/core/router/app_router.dart`:

```dart
GoRoute(
  path: '/my-page',
  name: 'my-page',
  builder: (context, state) => const MyPage(),
),
```

Navigate:

```dart
// Push
context.push('/my-page');

// Go (replace)
context.go('/my-page');

// Pop
context.pop();
```

## State Management

This template uses **manual state management** with `StatefulWidget` and `setState()`.

You can integrate your preferred state management solution:

- BLoC/Cubit
- Riverpod
- Provider
- GetX
- etc.

The architecture supports any approach without modifications.

## Environment Configuration

Set environment variables:

```bash
flutter run --dart-define=API_BASE_URL=https://api.example.com
```

Access in code:

```dart
const String.fromEnvironment('API_BASE_URL', defaultValue: 'https://default.com')
```

## License

This project is part of the Flutter Base Source monorepo.
