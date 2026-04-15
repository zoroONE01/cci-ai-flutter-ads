---
name: use-core-domain
description: 'Use the core_domain package for pure domain primitives: Either<Failure, Success>, UseCase, ValueObject, Entity, and Failure types. Use when: creating use cases, defining domain entities, implementing value objects, handling errors with Either/Left/Right, defining failure types for clean architecture domain layer.'
argument-hint: 'What domain primitive you need (Either, UseCase, ValueObject, Entity, Failure)'
user-invocable: true
---

# Core Domain Package (`package:core_domain`)

Pure Dart domain primitives — ZERO Flutter/infrastructure dependencies. Foundation for Clean Architecture.

**Import:** `import 'package:core_domain/core_domain.dart';`

## When to Use

- Defining domain entities with identity
- Creating value objects with validation (email, password, age, etc.)
- Writing use cases (async, no-params, stream)
- Handling errors with `Either<Failure, Success>` instead of throwing
- Defining typed failure classes for domain operations

## File Structure

```
core_domain/lib/
├── core_domain.dart         # Barrel export
├── failures/
│   └── failure.dart         # Failure base + ServerFailure, NetworkFailure, CacheFailure, etc.
├── models/
│   ├── either.dart          # Either<L, R>, Left, Right, EitherAsync extension
│   ├── entity.dart          # Entity, EntityWithId<T>
│   └── value_object.dart    # ValueObject<T>
└── usecases/
    └── usecase.dart         # UseCase, NoParamsUseCase, StreamUseCase
```

## API Quick Reference

### Either<L, R> — Disjoint Union

```dart
// Create
final Either<Failure, User> success = Right(user);
final Either<Failure, User> failure = Left(ServerFailure(message: 'Error'));

// Pattern match (PREFERRED)
result.fold(
  (Failure failure) => showError(failure.message),
  (User user) => showUser(user),
);

// Transform
result.map((user) => user.name);           // Map Right value
result.mapLeft((failure) => OtherFailure()); // Map Left value
result.flatMap((user) => fetchProfile(user.id)); // Chain operations

// Extract
result.getOrThrow();                   // Right value or throws
result.getOrElse(defaultUser);         // Right value or default
result.getOrElseCompute((failure) => fallbackUser);
result.getRightOrNull();               // Right? 
result.getLeftOrNull();                // Left?

// Check
result.isRight;  // true if success
result.isLeft;   // true if failure

// Side effects
result.onRight((user) => log('Got user'));
result.onLeft((failure) => log('Failed'));
```

**Async extension** (`Future<Either<L, R>>`):
```dart
await futureResult.mapAsync((user) => user.name);
await futureResult.flatMapAsync((user) => fetchProfile(user.id));
await futureResult.foldAsync(onLeft, onRight);
```

### Failure Types

```dart
// Base (abstract, extends Equatable)
Failure({required String message, String? code, dynamic originalError})

// Built-in types:
ServerFailure({required message, code?, originalError?})
NetworkFailure({message: 'No internet connection', code: 'NETWORK_ERROR'})
CacheFailure({required message, code: 'CACHE_ERROR'})
ValidationFailure({required message, code: 'VALIDATION_ERROR'})
AuthenticationFailure({message: 'Authentication failed', code: 'AUTH_ERROR'})
PermissionFailure({message: 'Permission denied', code: 'PERMISSION_DENIED'})
NotFoundFailure({message: 'Resource not found', code: 'NOT_FOUND'})
UnknownFailure({message: 'An unexpected error occurred', code: 'UNKNOWN_ERROR'})
```

**Custom failure:**
```dart
class PaymentFailure extends Failure {
  const PaymentFailure({
    required super.message,
    super.code = 'PAYMENT_ERROR',
    super.originalError,
  });
}
```

### Use Cases

Three base types — all return `Either<Failure, T>`:

```dart
// 1. Standard async with params
class LoginUseCase implements UseCase<User, LoginParams> {
  final AuthRepository _repository;
  const LoginUseCase(this._repository);

  @override
  Future<Either<Failure, User>> call(LoginParams params) async {
    try {
      final email = EmailAddress.from(params.email);
      final password = Password.from(params.password);
      return await _repository.login(email: email, password: password);
    } on Exception catch (e) {
      return const Left(ValidationFailure(message: 'Invalid input'));
    }
  }
}

// 2. No params
class LogoutUseCase implements NoParamsUseCase<void> {
  final AuthRepository _repository;
  const LogoutUseCase(this._repository);

  @override
  Future<Either<Failure, void>> call() => _repository.logout();
}

// 3. Stream
class ObserveUserUseCase implements StreamUseCase<User?, NoParams> {
  @override
  Stream<Either<Failure, User?>> call(NoParams params);
}
```

### Entity

```dart
// Base entity (uses Equatable)
class Product extends Entity {
  final String name;
  final double price;
  const Product({required this.name, required this.price});

  @override
  List<Object?> get props => [name, price];
}

// Entity with ID (most common)
class User extends EntityWithId<String> {
  final String email;
  const User({required super.id, required this.email});

  @override
  List<Object?> get props => [id, email];
}
```

### ValueObject<T>

```dart
class EmailAddress extends ValueObject<String> {
  const EmailAddress._(super.value);

  factory EmailAddress.from(String email) {
    if (!_isValid(email)) throw ArgumentError('Invalid email: $email');
    return EmailAddress._(email.trim().toLowerCase());
  }

  static bool _isValid(String email) =>
      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);

  static bool isValid(String email) => _isValid(email);
}
```

**Pattern:** Private constructor `._()`, factory `from()` validates then constructs, static `isValid()` for non-throwing check.

## Common Recipes

### New Use Case Checklist

1. Define params class (or skip for `NoParamsUseCase`)
2. Implement `UseCase<Result, Params>` or `NoParamsUseCase<Result>`
3. Inject repository via constructor
4. Wrap value object creation in try/catch → return `Left(ValidationFailure)` on error
5. Delegate to repository, return its `Either` result

### New Failure Type

```dart
class OrderFailure extends Failure {
  const OrderFailure({required super.message, super.code, super.originalError});
}

class OutOfStockFailure extends OrderFailure {
  const OutOfStockFailure({String message = 'Item out of stock'})
      : super(message: message, code: 'OUT_OF_STOCK');
}
```

## Rules

- **NEVER** throw exceptions from domain layer — always return `Either<Failure, T>`
- **NEVER** import Flutter or infrastructure packages in `core_domain`
- **ALWAYS** use `const` constructors for Failure and ValueObject
- **ALWAYS** override `props` for Equatable in Entity subclasses
- **ALWAYS** validate in ValueObject factory constructor
