---
name: use-feature-auth
description: 'Use the feature_auth package for authentication: login, sign up, sign out, password reset, Google sign-in, auth state observation, user entity, email/password value objects, auth failures, Riverpod auth state, Firebase and REST API data sources. Use when: implementing auth flow, creating login/signup screens, managing auth state, extending authentication features.'
argument-hint: 'What auth feature you need (login, signup, state management, data sources, extending auth)'
user-invocable: true
---

# Feature Auth Package (`package:feature_auth`)

Complete authentication module with Clean Architecture: domain, data, and presentation layers.

**Import:** `import 'package:feature_auth/feature_auth.dart';`

## When to Use

- Implementing login/signup/logout flows
- Managing authentication state with Riverpod
- Observing auth state changes (logged in/out)
- Extending auth with new providers or use cases
- Creating auth-related UI screens

## File Structure

```
feature_auth/lib/
├── feature_auth.dart                  # Barrel export
├── domain/
│   ├── entities/
│   │   └── user_entity.dart           # UserEntity (Freezed)
│   ├── value_objects/
│   │   ├── email_address.dart         # EmailAddress value object
│   │   └── password.dart              # Password value object
│   ├── failures/
│   │   └── auth_failures.dart         # AuthFailure + 11 specific subtypes
│   ├── repositories/
│   │   └── auth_repository.dart       # Abstract AuthRepository
│   └── usecases/
│       ├── sign_in_with_email_usecase.dart
│       ├── sign_up_with_email_usecase.dart
│       ├── sign_in_with_google_usecase.dart
│       ├── sign_out_usecase.dart
│       ├── get_current_user_usecase.dart
│       ├── observe_auth_state_usecase.dart
│       └── send_password_reset_email_usecase.dart
├── data/
│   ├── models/
│   │   ├── user_model.dart            # UserModel (Freezed DTO)
│   │   ├── auth_response_model.dart   # AuthResponseModel
│   │   └── token_response_model.dart  # TokenResponseModel
│   ├── datasources/
│   │   ├── firebase_auth_datasource.dart  # Firebase implementation
│   │   └── rest_api_auth_datasource.dart  # REST API implementation
│   ├── repositories/
│   │   └── auth_repository_impl.dart  # Repository implementation
│   └── services/
│       └── auth_api_service.dart      # Retrofit API service
└── presentation/
    ├── providers/
    │   ├── auth_providers.dart        # Riverpod providers
    │   └── auth_notifier.dart         # State notifier
    └── state/
        └── auth_state.dart            # AuthState (Freezed)
```

## Domain Layer API

### UserEntity (Freezed)

```dart
const UserEntity({
  required String id,
  required String email,
  String? displayName,
  String? photoUrl,
  String? phoneNumber,
  bool emailVerified = false,
  DateTime? createdAt,
  DateTime? lastSignInAt,
});
```

### Value Objects

```dart
// Email — throws ArgumentError if invalid
final email = EmailAddress.from('user@example.com');
email.value;  // 'user@example.com' (trimmed, lowercased)
EmailAddress.isValid('test@test.com');  // true (non-throwing)

// Password — throws ArgumentError if < 8 chars
final password = Password.from('SecurePass123');
password.value;
Password.isValid('12345678');           // true
Password.isStrongPassword('Pass1!');    // requires upper, lower, digit, special
Password.minLength;                     // 8
```

### Auth Failures

All extend `AuthFailure` which extends `Failure`:

| Failure | Default Message | Code |
|---------|----------------|------|
| `EmailAlreadyInUseFailure` | Email already in use | `EMAIL_ALREADY_IN_USE` |
| `InvalidEmailFailure` | Invalid email format | `INVALID_EMAIL` |
| `WrongPasswordFailure` | Wrong password | `WRONG_PASSWORD` |
| `UserNotFoundFailure` | User not found | `USER_NOT_FOUND` |
| `UserDisabledFailure` | User disabled | `USER_DISABLED` |
| `TooManyRequestsFailure` | Too many requests | `TOO_MANY_REQUESTS` |
| `OperationNotAllowedFailure` | Operation not allowed | `OPERATION_NOT_ALLOWED` |
| `WeakPasswordFailure` | Password too weak | `WEAK_PASSWORD` |
| `InvalidCredentialFailure` | Invalid credential | `INVALID_CREDENTIAL` |
| `SessionExpiredFailure` | Session expired | `SESSION_EXPIRED` |
| `RequiresRecentLoginFailure` | Requires recent login | `REQUIRES_RECENT_LOGIN` |

### AuthRepository Interface

```dart
abstract class AuthRepository {
  Future<Either<Failure, UserEntity?>> getCurrentUser();
  Stream<Either<Failure, UserEntity?>> get authStateChanges;

  Future<Either<Failure, UserEntity>> signInWithEmailAndPassword({
    required EmailAddress email,
    required Password password,
  });
  Future<Either<Failure, UserEntity>> signUpWithEmailAndPassword({
    required EmailAddress email,
    required Password password,
    String? displayName,
  });
  Future<Either<Failure, UserEntity>> signInWithGoogle();
  Future<Either<Failure, UserEntity>> signInWithApple();
  Future<Either<Failure, UserEntity>> signInAnonymously();

  Future<Either<Failure, void>> signOut();
  Future<Either<Failure, void>> sendPasswordResetEmail({required EmailAddress email});
  Future<Either<Failure, void>> updatePassword({required Password oldPassword, required Password newPassword});
  Future<Either<Failure, UserEntity>> updateProfile({String? displayName, String? photoUrl});
  Future<Either<Failure, void>> deleteAccount({required Password password});
  Future<Either<Failure, void>> sendEmailVerification();
  Future<Either<Failure, void>> refreshToken();
  Future<Either<Failure, bool>> isAuthenticated();
}
```

### Use Cases

```dart
// Sign in
final signIn = SignInWithEmailUseCase(repository);
final result = await signIn(SignInParams(email: emailVO, password: passwordVO));

// Sign up
final signUp = SignUpWithEmailUseCase(repository);
final result = await signUp(SignUpParams(email: emailVO, password: passwordVO, displayName: 'John'));

// Google sign in
final googleSignIn = SignInWithGoogleUseCase(repository);
final result = await googleSignIn();

// Sign out
final signOut = SignOutUseCase(repository);
await signOut();

// Get current user
final getCurrent = GetCurrentUserUseCase(repository);
final Either<Failure, UserEntity?> result = await getCurrent();

// Observe auth state (stream)
final observe = ObserveAuthStateUseCase(repository);
final Stream<Either<Failure, UserEntity?>> stream = observe();

// Password reset
final resetPassword = SendPasswordResetEmailUseCase(repository);
await resetPassword(SendPasswordResetEmailParams(email: emailVO));
```

## Data Layer API

### UserModel (Freezed DTO)

```dart
// Create from JSON
final user = UserModel.fromJson(json);

// Create from Firebase user
final user = UserModel.fromFirebase(firebaseUser);

// Convert to domain entity
final UserEntity entity = user.toDomain();

// Create from domain entity
final UserModel model = UserModel.fromDomain(entity);
```

### Data Sources

**Firebase** (for mobile apps with Firebase Auth):
```dart
final ds = FirebaseAuthDataSourceImpl(firebaseAuthService);
// Full auth operations delegating to FirebaseAuthService
```

**REST API** (for custom backend):
```dart
final ds = RestApiAuthDataSourceImpl(authApiService, storageService);
// Auth via HTTP calls + local token storage
```

### AuthApiService (Retrofit)

Retrofit-generated HTTP client for REST API auth endpoints. Auto-generates from abstract class annotations.

## Presentation Layer

### AuthState (Freezed)

```dart
// Auth states used with Riverpod
AuthState.initial()
AuthState.loading()
AuthState.authenticated(user: userEntity)
AuthState.unauthenticated()
AuthState.error(message: 'Error message')
```

### Riverpod Providers

```dart
// Access auth state in widgets
final authState = ref.watch(authProvider);

authState.when(
  initial: () => SplashScreen(),
  loading: () => AppLoadingIndicator(),
  authenticated: (user) => HomeScreen(user: user),
  unauthenticated: () => LoginScreen(),
  error: (message) => AppErrorState(message: message),
);
```

## Common Patterns

### Login Flow

```dart
// In presentation/provider
Future<void> login(String email, String password) async {
  state = const AuthState.loading();
  try {
    final emailVO = EmailAddress.from(email);
    final passwordVO = Password.from(password);
    final result = await _signInUseCase(SignInParams(email: emailVO, password: passwordVO));
    result.fold(
      (failure) => state = AuthState.error(message: failure.message),
      (user) => state = AuthState.authenticated(user: user),
    );
  } on ArgumentError catch (e) {
    state = AuthState.error(message: e.message);
  }
}
```

### Extending with New Auth Provider

1. Add method to `AuthRepository` interface
2. Add method to datasource (Firebase or REST)
3. Implement in `AuthRepositoryImpl`
4. Create new use case (e.g., `SignInWithAppleUseCase`)
5. Wire up in presentation provider

## Code Generation

This package uses Freezed, json_serializable, Riverpod generator, and Retrofit generator:

```bash
make build    # Generate all
make watch    # Watch mode
```

## Rules

- **ALWAYS** validate email/password with value objects before calling repository
- **ALWAYS** handle `Either` result with `fold` — never `getOrThrow` in presentation
- **NEVER** use `FirebaseAuthService` directly in presentation — go through use cases
- **PREFER** `FirebaseAuthDataSource` for mobile, `RestApiAuthDataSource` for custom backend
- **RUN** `make build` after modifying Freezed/Retrofit/Riverpod annotated files
