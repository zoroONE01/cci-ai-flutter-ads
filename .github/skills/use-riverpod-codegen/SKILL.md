---
name: use-riverpod-codegen
description: 'Use when implementing or refactoring Riverpod state management in this monorepo, especially when deciding between generated providers and manual providers. Prefer @riverpod code generation with build_runner for consistency, type-safety, family params, and notifier patterns.'
argument-hint: 'Use case/provider goal, input params, and expected state shape'
user-invocable: true
---

# Riverpod Code Generation Workflow

Chuẩn Riverpod cho repo này là **code generation trước**, không ưu tiên tạo provider thủ công trừ khi có lý do đặc biệt.

## Khi nào dùng

- Tạo provider mới cho repository/service/use case
- Tạo stateful logic với Notifier/AsyncNotifier
- Refactor provider thủ công sang generated provider
- Cần family params type-safe

## Rule cốt lõi

1. **Ưu tiên `@riverpod` + generated provider**
2. Dùng provider thủ công chỉ khi codegen không đáp ứng được yêu cầu cụ thể
3. Mọi thay đổi liên quan annotation phải chạy codegen (`make build`)

## Thiết lập file

```dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'user_provider.g.dart';
```

- `part` phải đúng tên file hiện tại
- Không bỏ qua generated file trong quá trình verify

## Pattern 1 — Stateless dependency provider

```dart
@riverpod
AuthRepository authRepository(AuthRepositoryRef ref) {
  return AuthRepositoryImpl(
    ref.watch(authRemoteDataSourceProvider),
  );
}
```

Generated name mặc định: `authRepositoryProvider`.

## Pattern 2 — Future data provider

```dart
@riverpod
Future<UserEntity?> currentUser(CurrentUserRef ref) async {
  final GetCurrentUserUseCase useCase = ref.watch(getCurrentUserUseCaseProvider);
  final result = await useCase();
  return result.fold(
    (_) => null,
    (user) => user,
  );
}
```

## Pattern 3 — Notifier/AsyncNotifier

```dart
@riverpod
class AuthController extends _$AuthController {
  @override
  FutureOr<AuthState> build() {
    return const AuthState.initial();
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();

    final SignInWithEmailUseCase useCase = ref.read(signInWithEmailUseCaseProvider);
    final result = await useCase(
      SignInParams(
        email: EmailAddress.from(email),
        password: Password.from(password),
      ),
    );

    state = AsyncData(
      result.fold(
        (failure) => AuthState.error(message: failure.message),
        (user) => AuthState.authenticated(user: user),
      ),
    );
  }
}
```

## Pattern 4 — Family params

```dart
@riverpod
Future<UserEntity?> userById(
  UserByIdRef ref,
  String userId,
) async {
  final UserRepository repo = ref.watch(userRepositoryProvider);
  final result = await repo.getUserById(userId);
  return result.getRightOrNull();
}
```

## UI usage

```dart
class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);

    return currentUser.when(
      data: (user) => Text(user?.email ?? '-'),
      loading: () => const CircularProgressIndicator(),
      error: (error, _) => Text(error.toString()),
    );
  }
}
```

## Build & verify

Ưu tiên Makefile:

```bash
make build
make check
```

Fallback khi cần:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Checklist trước khi merge

- [ ] Đã dùng `@riverpod` thay vì provider thủ công (hoặc có lý do documented)
- [ ] Có `part '*.g.dart'` đúng tên file
- [ ] Chạy `make build` và generated file được cập nhật
- [ ] Chạy `make check` không có analyzer/test lỗi
- [ ] Không import relative path; dùng `package:` imports

## Khi nào chấp nhận provider thủ công

Chỉ chấp nhận nếu:
- Cần kỹ thuật đặc thù chưa hỗ trợ tốt qua annotation,
- Hoặc có bug thực tế từ generator trong context hiện tại.

Khi đó phải ghi rõ trong PR: **why manual / tradeoff / plan để quay lại codegen**.
