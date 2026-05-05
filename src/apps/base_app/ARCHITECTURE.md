# Clean Architecture với Riverpod

Ứng dụng này được triển khai theo kiến trúc Clean Architecture kết hợp với Riverpod để quản lý state và dependency injection.

## Cấu trúc thư mục

```
lib/
├── core/                           # Core application logic
│   ├── providers/                  # Core Riverpod providers
│   │   └── core_providers.dart    # DioClient, Storage, Config providers
│   ├── router/                     # Navigation
│   │   ├── router_provider.dart   # GoRouter provider with auth integration
│   │   └── app_router.dart        # Legacy router (deprecated)
│   ├── constants/                  # App-wide constants
│   └── utils/                      # Utility functions
│
├── features/                       # Feature modules (Clean Architecture)
│   └── auth/                       # Authentication feature
│       ├── data/                   # Data layer
│       │   └── providers/          # Data providers & repositories
│       │       └── auth_providers.dart
│       ├── domain/                 # Domain layer
│       │   ├── entities/           # Business entities
│       │   ├── repositories/       # Repository interfaces
│       │   └── usecases/           # Business logic
│       └── presentation/           # Presentation layer
│           ├── pages/              # UI screens
│           │   └── login_page.dart
│           ├── providers/          # State management providers
│           │   └── auth_state_provider.dart
│           ├── state/              # State models
│           │   └── auth_state.dart
│           └── widgets/            # Feature-specific widgets
│
├── presentation/                   # Shared presentation layer
│   ├── pages/                      # Common pages
│   │   ├── home/
│   │   └── splash/
│   └── widgets/                    # Shared widgets
│
├── app.dart                        # Root app widget
└── main.dart                       # App entry point
```

## Kiến trúc Clean Architecture

### 1. Domain Layer (Business Logic)

- **Entities**: Các đối tượng nghiệp vụ cốt lõi (từ package `core_domain`)
- **Use Cases**: Các trường hợp sử dụng đại diện cho logic nghiệp vụ
- **Repository Interfaces**: Định nghĩa các giao diện cho data layer

### 2. Data Layer

- **Repository Implementations**: Triển khai các interface từ domain layer
- **Data Sources**:
  - Remote: Firebase, REST API
  - Local: Secure Storage, Shared Preferences
- **Models**: DTOs để serialize/deserialize data

### 3. Presentation Layer

- **Pages**: Các màn hình UI
- **Widgets**: Components tái sử dụng
- **State**: Freezed state models
- **Providers**: Riverpod providers để quản lý state

## Riverpod Architecture

### Core Providers (`lib/core/providers/core_providers.dart`)

```dart
// Environment configuration
environmentConfigProvider

// Storage services
localStorageServiceProvider
secureStorageServiceProvider

// Network client
dioClientProvider
```

### Feature Providers

#### Auth Providers (`lib/features/auth/data/providers/auth_providers.dart`)

```dart
// Data sources
firebaseAuthDataSourceProvider
authLocalDataSourceProvider

// Repository
authRepositoryProvider

// Use cases
loginUseCaseProvider
logoutUseCaseProvider
signUpUseCaseProvider
getCurrentUserUseCaseProvider
watchAuthStateUseCaseProvider

// Auth state stream
authStateStreamProvider
```

#### Auth State Provider (`lib/features/auth/presentation/providers/auth_state_provider.dart`)

```dart
// State management
authNotifierProvider
```

## Sử dụng Riverpod

### 1. Đọc Provider trong Widget

```dart
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Đọc một lần
    final config = ref.read(environmentConfigProvider);
    
    // Watch để rebuild khi thay đổi
    final authState = ref.watch(authNotifierProvider);
    
    return Widget();
  }
}
```

### 2. Gọi Methods từ Notifier

```dart
// Login
await ref.read(authNotifierProvider.notifier).login(email, password);

// Logout
await ref.read(authNotifierProvider.notifier).logout();
```

### 3. Listen to Changes

```dart
ref.listen<AuthState>(authNotifierProvider, (previous, next) {
  next.maybeWhen(
    error: (message) => showError(message),
    authenticated: (user) => navigateToHome(),
    orElse: () {},
  );
});
```

## Packages được sử dụng

### Workspace Packages

- **core**: Core utilities, network, storage
- **core_domain**: Base domain models (failures, use cases)
- **core_design_system**: UI components, themes
- **core_configuration**: Environment configuration
- **core_localization**: i18n support
- **core_firebase**: Firebase integration

### State Management

- **flutter_riverpod**: State management framework
- **riverpod_annotation**: Code generation cho providers
- **riverpod_generator**: Generator cho Riverpod

### Code Generation Overview

- **freezed**: Immutable state models
- **json_serializable**: JSON serialization
- **build_runner**: Code generation runner

### Navigation

- **go_router**: Declarative routing

## Code Generation

### Generate Code

```bash
# Trong thư mục base_app
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Watch Mode (Development)

```bash
flutter pub run build_runner watch --delete-conflicting-outputs
```

## Thêm Feature Mới

### 1. Tạo cấu trúc thư mục

```
lib/features/my_feature/
├── data/
│   └── providers/
│       └── my_feature_providers.dart
├── presentation/
    ├── pages/
    ├── providers/
    │   └── my_feature_state_provider.dart
    ├── state/
    │   └── my_feature_state.dart
    └── widgets/
```

### 2. Tạo State với Freezed

```dart
@freezed
class MyFeatureState with _$MyFeatureState {
  const factory MyFeatureState.initial() = _Initial;
  const factory MyFeatureState.loading() = _Loading;
  const factory MyFeatureState.data(MyData data) = _Data;
  const factory MyFeatureState.error(String message) = _Error;
}
```

### 3. Tạo Providers

```dart
// Repository provider
@Riverpod(keepAlive: true)
MyRepository myRepository(MyRepositoryRef ref) {
  return MyRepositoryImpl(
    dataSource: ref.watch(myDataSourceProvider),
  );
}

// State provider
@riverpod
class MyFeatureNotifier extends _$MyFeatureNotifier {
  @override
  MyFeatureState build() => const MyFeatureState.initial();
  
  Future<void> doSomething() async {
    state = const MyFeatureState.loading();
    // ... logic
  }
}
```

### 4. Run Code Generation

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## Best Practices

### 1. Dependency Injection

- Sử dụng `@Riverpod(keepAlive: true)` cho singleton providers (repositories, services)
- Sử dụng `@riverpod` cho ephemeral providers (use cases, state notifiers)

### 2. State Management

- Sử dụng Freezed cho immutable state models
- Implement proper loading, error, và success states
- Handle errors gracefully với try-catch

### 3. Navigation

- Centralize routes trong `AppRoutes`
- Sử dụng router provider để integrate với auth state
- Implement proper redirects based on auth status

### 4. Error Handling

- Use domain failures thay vì exceptions
- Map data layer exceptions sang domain failures
- Show user-friendly error messages

### 5. Testing

- Mock providers với `ProviderContainer`
- Override providers trong tests
- Test business logic in use cases

## Troubleshooting

### Generated files không tìm thấy

```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Provider not found

- Kiểm tra import đúng file
- Đảm bảo đã run code generation
- Kiểm tra provider đã được export trong file

### Build errors

- Clean build cache: `flutter clean`
- Delete `.dart_tool` và `pubspec.lock`
- Run `flutter pub get` lại
