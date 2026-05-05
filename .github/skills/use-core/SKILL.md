---
name: use-core
description: 'Use the core package for HTTP networking (DioClient), local/secure storage, exceptions, validators, utilities, and extensions. Use when: making API calls, storing data, handling network errors, formatting strings/numbers/dates, writing form validators, using BuildContext/String/num/DateTime extensions.'
argument-hint: 'What infrastructure feature you need (networking, storage, validation, utils, extensions)'
user-invocable: true
---

# Core Package (`package:core`)

Infrastructure package providing networking, storage, exceptions, utilities, and extensions.

**Import:** `import 'package:core/core.dart';`

## When to Use

- Making HTTP API calls (GET/POST/PUT/PATCH/DELETE)
- Storing non-sensitive data (SharedPreferences) or secrets (flutter_secure_storage)
- Handling/throwing typed exceptions (Network, Storage, Validation)
- Validating form inputs (email, password, phone, URL, credit card)
- Formatting strings, numbers, dates, or using extension methods
- Checking network connectivity

## File Structure

```
core/lib/
├── core.dart                    # Barrel export
├── exceptions/                  # AppException, NetworkException, StorageException, ValidationException
├── network/                     # DioClient, ApiResponse, ApiEndpoints, ConnectivityService, interceptors
├── storage/                     # LocalStorageService, SecureStorageService, StorageKeys
├── utils/                       # Validators, AppLogger, StringUtils, NumberUtils, DateTimeUtils
└── extensions/                  # String, num, DateTime, BuildContext, Widget extensions
```

## API Quick Reference

### HTTP Networking — DioClient

```dart
final dioClient = DioClient(
  baseUrl: 'https://api.example.com',
  connectTimeout: Duration(seconds: 30),  // default
  receiveTimeout: Duration(seconds: 30),  // default
);

// HTTP methods — all return Future<Response<T>>
await dioClient.get<Map<String, dynamic>>('/users');
await dioClient.post<Map<String, dynamic>>('/auth/login', data: body);
await dioClient.put<Map<String, dynamic>>('/users/1', data: body);
await dioClient.patch<Map<String, dynamic>>('/users/1', data: body);
await dioClient.delete<void>('/users/1');
await dioClient.download('/files/report.pdf', savePath);

// Add custom interceptor
dioClient.addInterceptor(myInterceptor);

// Access underlying Dio
dioClient.dio;
```

**Built-in interceptors (applied in order):**
1. `LoggingInterceptor` — logs requests/responses in debug mode
2. `AuthInterceptor` — adds `Authorization: Bearer {token}` header
   - `AuthInterceptor.setToken(token)` / `AuthInterceptor.clearToken()`
   - Auto-clears token on 401
3. `ErrorInterceptor` — logs errors in debug mode

### API Response Wrapper

```dart
final response = ApiResponse<User>.success(data: user, message: 'OK', statusCode: 200);
final error = ApiResponse<User>.error(message: 'Not found', statusCode: 404);
final parsed = ApiResponse<User>.fromJson(json, (data) => User.fromJson(data));
final json = response.toJson(toJsonT: (user) => user.toJson());
// Properties: data, message, statusCode, success, metadata
```

### API Endpoints (Constants)

```dart
ApiEndpoints.auth          // '/auth'
ApiEndpoints.authLogin     // '/auth/login'
ApiEndpoints.authRegister  // '/auth/register'
ApiEndpoints.authLogout    // '/auth/logout'
ApiEndpoints.authRefresh   // '/auth/refresh'
ApiEndpoints.authMe        // '/auth/me'
ApiEndpoints.users         // '/users'
ApiEndpoints.usersProfile  // '/users/profile'
```

### Network Connectivity

```dart
final connectivity = ConnectivityService();
final bool hasNet = await connectivity.hasConnection();
connectivity.onConnectivityChanged.listen((bool connected) { ... });
connectivity.dispose();  // Clean up
```

### Exceptions

```dart
// Base: AppException({required message, code?, originalException?, stackTrace?})

// NetworkException (factory constructors)
throw NetworkException.noConnection();
throw NetworkException.timeout();
throw NetworkException.serverError(message: 'Internal error', statusCode: 500);
throw NetworkException.unauthorized();
throw NetworkException.forbidden();
throw NetworkException.notFound();
throw NetworkException.badRequest(message: 'Missing field');

// StorageException
throw StorageException({required message, code?});
throw StorageException.securityError();

// ValidationException
throw ValidationException({required message, fieldErrors?});
throw ValidationException.field(field: 'email', message: 'Invalid');
throw ValidationException.multipleFields(fieldErrors: {'email': '...', 'password': '...'});
```

### Storage

**LocalStorageService** (SharedPreferences — non-sensitive data):
```dart
final storage = LocalStorageService();
await storage.init();  // CRITICAL: must call before use

await storage.setString('key', 'value');
final String? val = storage.getString('key');
// Also: setInt/getInt, setDouble/getDouble, setBool/getBool, setStringList/getStringList
storage.containsKey('key');
await storage.remove('key');
await storage.clear();
```

**SecureStorageService** (flutter_secure_storage — tokens, passwords):
```dart
final secure = SecureStorageService();
await secure.write(key: 'auth_token', value: token);
final String? token = await secure.read(key: 'auth_token');
await secure.delete(key: 'auth_token');
await secure.deleteAll();
final bool exists = await secure.containsKey(key: 'auth_token');
final Map<String, String> all = await secure.readAll();
```

**StorageKeys** (constants):
```dart
StorageKeys.accessToken, .refreshToken, .userId, .userEmail
StorageKeys.theme, .language, .isFirstLaunch, .onboardingCompleted
StorageKeys.notificationsEnabled, .biometricEnabled, .autoLoginEnabled
StorageKeys.cacheVersion, .lastSyncTime
```

### Form Validators

All return `String?` (error message or null):

```dart
Validators.email('test@example.com');
Validators.password('Pass123!', minLength: 8, requireUppercase: true);
Validators.phoneNumber('+84123456789');
Validators.required(value, fieldName: 'Name');
Validators.minLength(value, 3);
Validators.maxLength(value, 100);
Validators.numberRange(value, 1, 100);
Validators.url('https://example.com');
Validators.creditCard('4111111111111111');
Validators.matches(password, confirmPassword, fieldName: 'Password');
Validators.combine(value, [Validators.required, Validators.email]);
```

### Utilities

**AppLogger** (singleton):
```dart
logger.debug('message');
logger.info('message');
logger.warning('message');
logger.error('message', error, stackTrace);
logger.fatal('message');
```

**StringUtils** — `capitalize`, `capitalizeWords`, `toSnakeCase`, `toCamelCase`, `toPascalCase`, `mask`, `removeDiacritics`, `randomString`, `isEmail`, `isUrl`, `isPhoneNumber`, `isNumeric`

**NumberUtils** — `format`, `formatCurrency`, `formatPercentage`, `formatFileSize`, `abbreviate`, `toRoman`, `random`, `percentage`

**DateTimeUtils** — `format`, `formatRelative`, `parse`, `isToday`, `isYesterday`, `startOfDay`, `endOfDay`, `daysBetween`

### Extensions

**String extensions** (`'text'.capitalize`, `.isEmail`, `.toCamelCase`, `.maskEmail`, `.toIntOrNull`, `.containsIgnoreCase`, `.truncate`)

**Num extensions** (`42.toCurrency()`, `.toFileSize()`, `.toCompact()`, `.inRange(1, 100)`, `.roundToDecimal(2)`, `.seconds`)

**DateTime extensions** (`.isToday`, `.isPast`, `.isFuture`, `.startOfDay`, `.toDateString`, `.isLeapYear`)

**BuildContext extensions** — Theme, MediaQuery, Navigator helpers

**Widget extensions** — Styling/composition helpers

## Common Patterns

### Repository with Error Handling

```dart
class UserRepositoryImpl implements UserRepository {
  final DioClient _dioClient;

  @override
  Future<Either<Failure, User>> getUser(String id) async {
    try {
      final Response<Map<String, dynamic>> response =
          await _dioClient.get('${ApiEndpoints.users}/$id');
      return Right(User.fromJson(response.data!));
    } on NetworkException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.code));
    }
  }
}
```

### Token Management

```dart
// After login
await secureStorage.write(key: StorageKeys.accessToken, value: token);
AuthInterceptor.setToken(token);

// On logout
await secureStorage.delete(key: StorageKeys.accessToken);
AuthInterceptor.clearToken();
```

## Do NOT

- Use `DioClient` without try/catch on `NetworkException`
- Forget to call `storage.init()` on `LocalStorageService`
- Store sensitive data in `LocalStorageService` (use `SecureStorageService`)
- Use raw `Dio` instead of `DioClient`
