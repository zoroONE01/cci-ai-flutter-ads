# Workflow Implementation - Design System to Flutter App

## Tổng quan
Quy trình triển khai ứng dụng Flutter từ Design System, bao gồm 2 task chính với vòng lặp validation.

---

## TASK 01: Design System & UI Generation

### 1. Đầu vào
- **File Design.md**: File thiết kế ban đầu chứa các yêu cầu, màu sắc, typography, components, layout

### 2. Sinh Design System
- Chuẩn hóa Design.md thành **Design System** trên các tool:
  - Figma Design System
  - Stitch Design System
- Design System bao gồm:
  - Color palette
  - Typography system
  - Component library
  - Spacing & Layout rules
  - Icons & Assets

### 3. Sinh UI song song

#### 3.1. UI Figma
- Từ Design System → Sinh giao diện trên Figma
- Đầu ra: **UI Figma** (mockup visual)

#### 3.2. UI Flutter
- Từ Design System → Sinh code Flutter
- Đầu ra: **UI Flutter** (Flutter widgets code)

### 4. Xây dựng từ nhỏ đến lớn
- Bắt đầu từ **thẻ/component nhỏ nhất**:
  - Button, TextField, Card, etc.
- Kết hợp thành **widgets phức tạp hơn**
- Hoàn thiện **1 screen đầy đủ**
- **Ví dụ**: Login Screen

#### 4.1. Cấu trúc Folder cho UI Generated (Task 01)

**Nguyên tắc**: UI từ Task 01 phải **HOÀN TOÀN ĐỘC LẬP**, Task 02 chỉ **REFERENCE** chứ **KHÔNG SỬA** trực tiếp.

```
lib/
├── ui_generated/              # UI được sinh từ Design System (Task 01)
│   ├── design_tokens/         # Design System tokens
│   │   ├── colors.dart        # Color palette
│   │   ├── typography.dart    # Text styles
│   │   ├── spacing.dart       # Spacing constants
│   │   └── app_theme.dart     # Theme configuration
│   │
│   ├── atoms/                 # Component nhỏ nhất
│   │   ├── buttons/
│   │   │   ├── primary_button.dart
│   │   │   ├── secondary_button.dart
│   │   │   └── text_button.dart
│   │   ├── inputs/
│   │   │   ├── text_field.dart
│   │   │   ├── password_field.dart
│   │   │   └── search_field.dart
│   │   ├── icons/
│   │   │   └── app_icons.dart
│   │   └── images/
│   │       └── app_images.dart
│   │
│   ├── molecules/             # Kết hợp atoms
│   │   ├── form_field_with_label.dart
│   │   ├── icon_button_with_label.dart
│   │   └── card_header.dart
│   │
│   ├── organisms/             # UI phức tạp hơn
│   │   ├── login_form.dart
│   │   ├── navigation_bar.dart
│   │   └── product_card.dart
│   │
│   └── screens/               # Full screens (UI only - no logic)
│       └── login/
│           ├── login_screen_ui.dart      # Pure UI, no business logic
│           └── login_widgets.dart
│
└── features/                  # Task 02 - Architecture implementation
    └── login/
        ├── data/
        ├── domain/
        └── presentation/
            ├── bloc/
            ├── pages/
            │   └── login_page.dart       # Import từ ui_generated/
            └── widgets/                  # Custom wrappers nếu cần
```

#### 4.2. Quy trình Generate & Clone

**🎯 Task 01 (ui_generated/):**
- **MỤC ĐÍCH**: Generate UI thuần túy từ Design System
- Chỉ chứa UI (Stateless Widgets)
- **KHÔNG CÓ**:
  - ❌ Business logic
  - ❌ State management (Riverpod, BLoC, Provider)
  - ❌ API calls
  - ❌ Hooks (useEffect, useState, etc.)
- Chỉ nhận props đơn giản từ parent
- **ĐẦU RA**: Source code UI reference để clone

**🎯 Task 02 (features/):**
- **BƯỚC 1**: **CLONE** code UI từ `ui_generated/` sang `features/`
- **BƯỚC 2**: **MODIFY** code đã clone để thêm:
  - ✅ State management (HookRiverpod, Riverpod)
  - ✅ Hook widgets (HookConsumerWidget, useEffect, useState, etc.)
  - ✅ Business logic
  - ✅ API integration
  - ✅ Navigation
  - ✅ Error handling

**⚠️ QUAN TRỌNG**: 
- Task 02 **CLONE & MODIFY**, không import từ `ui_generated/`
- Sau khi clone, code trong `features/` độc lập hoàn toàn
- `ui_generated/` chỉ là template để regenerate khi Design System thay đổi

**Example - Quy trình Clone & Modify:**

```dart
// TASK 01 OUTPUT - ui_generated/screens/login/login_screen_ui.dart
// Pure UI, no logic
class LoginScreenUI extends StatelessWidget {
  final VoidCallback? onLoginPressed;
  final String? errorMessage;
  
  const LoginScreenUI({
    this.onLoginPressed,
    this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TextField(/* ... */),
          TextField(/* ... */),
          ElevatedButton(
            onPressed: onLoginPressed,
            child: Text('Login'),
          ),
          if (errorMessage != null)
            Text(errorMessage!, style: TextStyle(color: Colors.red)),
        ],
      ),
    );
  }
}
```

```dart
// TASK 02 - features/login/presentation/pages/login_page.dart
// CLONE từ ui_generated/ và THÊM logic với HookRiverpod

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class LoginPage extends HookConsumerWidget {  // ← Thêm HookConsumerWidget
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ← Thêm hooks
    final emailController = useTextEditingController();
    final passwordController = useTextEditingController();
    
    // ← Thêm Riverpod state
    final loginState = ref.watch(loginViewModelProvider);
    
    // ← Thêm side effects
    useEffect(() {
      if (loginState is LoginSuccess) {
        Navigator.pushReplacementNamed(context, '/home');
      }
      return null;
    }, [loginState]);

    return Scaffold(
      body: Column(
        children: [
          // ← Clone UI nhưng connect với controller
          TextField(
            controller: emailController,
            decoration: InputDecoration(labelText: 'Email'),
          ),
          TextField(
            controller: passwordController,
            obscureText: true,
            decoration: InputDecoration(labelText: 'Password'),
          ),
          ElevatedButton(
            // ← Thêm logic xử lý
            onPressed: loginState is LoginLoading 
              ? null 
              : () {
                  ref.read(loginViewModelProvider.notifier).login(
                    email: emailController.text,
                    password: passwordController.text,
                  );
                },
            child: loginState is LoginLoading
              ? CircularProgressIndicator()
              : Text('Login'),
          ),
          // ← Thêm xử lý lỗi với Riverpod state
          if (loginState is LoginError)
            Text(
              (loginState as LoginError).message,
              style: TextStyle(color: Colors.red),
            ),
        ],
      ),
    );
  }
}

// ← Thêm ViewModel với Riverpod
final loginViewModelProvider = 
    StateNotifierProvider<LoginViewModel, LoginState>(
  (ref) => LoginViewModel(ref.read(loginUseCaseProvider)),
);
```

#### 4.3. Lợi ích của quy trình Clone & Modify

✅ **Clean Separation**: Task 01 chỉ lo generate UI, Task 02 lo implement logic  
✅ **Easy to Regenerate**: Khi Design System thay đổi, regenerate `ui_generated/` và clone lại  
✅ **Full Control**: Task 02 có quyền modify toàn bộ UI sau khi clone  
✅ **No Dependencies**: Sau khi clone, `features/` không phụ thuộc vào `ui_generated/`  
✅ **Flexible Integration**: Dễ dàng tích hợp HookRiverpod, Hooks, và state management  
✅ **Independent Development**: Hai team có thể làm Task 01 và Task 02 song song  

#### 4.4. Workflow Clone

```
Design System
     ↓ Generate
ui_generated/ (Pure UI)
     ↓ Clone code  ← Bước này
features/ (Pure UI)
     ↓ Add logic
features/ (UI + Logic + Hooks + Riverpod)
```  

### 5. Validation (Bước quan trọng)

#### Kiểm tra UI Flutter:
- ✅ Có hoàn chỉnh không?
- ✅ Có đúng quy ước coding không?
- ✅ Có đúng Design System không?
- ✅ Responsive layout OK?

#### Kết quả validate:
- **PASS** ✅ → Chuyển sang Task 02
- **FAIL** ❌ → Quay lại bước sinh UI Figma (vòng lặp)

### 6. Đầu ra Task 01
- **UI Flutter Login hoàn chỉnh** trong folder `lib/ui_generated/`
- Bao gồm:
  - ✅ Design tokens (colors, typography, spacing)
  - ✅ Atoms (buttons, inputs, icons)
  - ✅ Molecules (composed components)
  - ✅ Organisms (complex UI blocks)
  - ✅ Login Screen UI (pure UI, no logic)
- **Đặc điểm**: 
  - Chỉ UI thuần túy (Stateless Widgets)
  - Độc lập, không chứa business logic
  - Sẵn sàng để Task 02 reference và tích hợp

---

## TASK 02: Implementation theo Architecture

### 1. Đầu vào
- **Page Login Code Flutter** từ Task 01

### 2. Implement theo kiến trúc skill của Project Flutter

#### Áp dụng Architecture Pattern:
- **State Management**: 
  - BLoC / Provider / Riverpod / GetX
  - State handling
  - Event handling
  
- **Navigation**:
  - Routing setup
  - Navigation flow
  - Deep linking (nếu cần)

- **Business Logic**:
  - Validation logic
  - Form handling
  - Error handling
  
- **API Integration**:
  - Authentication service
  - HTTP client setup
  - Error handling & retry logic
  - Loading states

### 3. Code Organization

```
lib/
├── ui_generated/              # ⚠️ Task 01 - Template để clone
│   ├── design_tokens/         # PURE UI - NO LOGIC
│   ├── atoms/
│   ├── molecules/
│   ├── organisms/
│   └── screens/
│       └── login/
│           └── login_screen_ui.dart  ← Source template
│
├── features/                  # ✅ Task 02 - Clone & Add Logic
│   └── login/
│       ├── data/              # Data layer
│       │   ├── models/
│       │   │   └── login_request_model.dart
│       │   ├── repositories/
│       │   │   └── login_repository_impl.dart
│       │   └── datasources/
│       │       └── login_remote_datasource.dart
│       │
│       ├── domain/            # Business logic layer
│       │   ├── entities/
│       │   │   └── user.dart
│       │   ├── repositories/
│       │   │   └── login_repository.dart
│       │   └── usecases/
│       │       └── login_usecase.dart
│       │
│       └── presentation/      # Presentation layer
│           ├── providers/     # Riverpod providers
│           │   ├── login_view_model.dart
│           │   └── login_providers.dart
│           ├── pages/
│           │   └── login_page.dart       ← Cloned & Modified với Hooks
│           └── widgets/                  ← Cloned atoms/molecules
│               ├── login_button.dart
│               └── login_text_field.dart
│
└── core/                      # Shared utilities
    ├── network/
    ├── error/
    └── utils/
```

**Quy trình Clone & Modify:**

**Step 1 - Clone:** Copy từ `ui_generated/` sang `features/`
```bash
# Pseudocode - clone UI template
cp ui_generated/screens/login/login_screen_ui.dart \
   features/login/presentation/pages/login_page.dart
```

**Step 2 - Modify:** Thêm HookRiverpod logic
```dart
// BEFORE (ui_generated/screens/login/login_screen_ui.dart)
class LoginScreenUI extends StatelessWidget {
  final VoidCallback? onLoginPressed;
  // Pure UI only
}

// AFTER (features/login/presentation/pages/login_page.dart)
class LoginPage extends HookConsumerWidget {  // ← Changed
  @override
  Widget build(BuildContext context, WidgetRef ref) {  // ← Changed
    // ✅ Add hooks
    final emailController = useTextEditingController();
    final passwordController = useTextEditingController();
    
    // ✅ Add Riverpod state
    final loginState = ref.watch(loginViewModelProvider);
    final loginViewModel = ref.read(loginViewModelProvider.notifier);
    
    // ✅ Add side effects
    useEffect(() {
      if (loginState is LoginSuccess) {
        Navigator.pushReplacementNamed(context, '/home');
      }
      return null;
    }, [loginState]);
    
    // UI code cloned from template + connected to logic
    return Scaffold(/* ... */);
  }
}
```

**Step 3 - Add ViewModel & Providers:**
```dart
// features/login/presentation/providers/login_view_model.dart
class LoginViewModel extends StateNotifier<LoginState> {
  final LoginUseCase _loginUseCase;
  
  LoginViewModel(this._loginUseCase) : super(LoginInitial());
  
  Future<void> login({required String email, required String password}) async {
    state = LoginLoading();
    final result = await _loginUseCase.execute(email, password);
    result.fold(
      (error) => state = LoginError(error.message),
      (user) => state = LoginSuccess(user),
    );
  }
}

// Providers
final loginViewModelProvider = 
    StateNotifierProvider<LoginViewModel, LoginState>(
  (ref) => LoginViewModel(ref.read(loginUseCaseProvider)),
);
```

### 4. Đầu ra Task 02
- **Page Login hoàn chỉnh** theo đúng kiến trúc project
- Có đầy đủ:
  - UI hoàn chỉnh
  - Business logic
  - State management
  - API integration
  - Error handling
  - Testing

---

## Workflow Diagram

### Main Workflow
```mermaid
flowchart TD
    Start([Bắt đầu]) --> DesignMD[Design.md]
    
    subgraph Task01["TASK 01: Design System & UI Generation"]
        DesignMD --> DesignSystem[Sinh Design System<br/>Chuẩn hóa trên Figma/Stitch]
        DesignSystem --> Parallel{Sinh UI song song}
        
        Parallel --> UIFigma[Sinh UI Figma<br/>từ Design System]
        Parallel --> UIFlutter[Sinh UI Flutter<br/>từ Design System]
        
        UIFlutter --> BuildSmall[Xây dựng từ thẻ nhỏ nhất<br/>đến hoàn thiện screen<br/>Ví dụ: Login Screen]
        
        BuildSmall --> FolderStructure[Generate vào<br/>lib/ui_generated/]
        
        FolderStructure --> Validate{Validate UI Flutter<br/>Kiểm tra hoàn chỉnh<br/>và quy ước}
        
        Validate -->|Chưa hoàn chỉnh/<br/>Sai quy ước| UIFigma
        Validate -->|Hoàn chỉnh| Task01Done[Task 01 hoàn tất<br/>ui_generated/ ready]
    end
    
    Task01Done --> Task02Start
    
    subgraph Task02["TASK 02: Implementation theo Architecture"]
        Task02Start[Import từ ui_generated/] --> Implement[Implement trong features/<br/>theo kiến trúc skill]
        
        Implement --> Components[Áp dụng Architecture:<br/>- State Management<br/>- Navigation<br/>- Business Logic<br/>- API Integration]
        
        Components --> FinalPage[Page Login hoàn chỉnh<br/>trong features/login/]
    end
    
    FinalPage --> End([Hoàn tất])
    
    style Start fill:#90EE90
    style End fill:#90EE90
    style FolderStructure fill:#FFD700
    style Task01Done fill:#FFD700
    style Validate fill:#FFA500
    style FinalPage fill:#98FB98
```

### Folder Integration Diagram
```mermaid
graph LR
    subgraph Task01["Task 01 Output"]
        UI[lib/ui_generated/<br/>- design_tokens/<br/>- atoms/<br/>- molecules/<br/>- organisms/<br/>- screens/login/]
    end
    
    subgraph Task02["Task 02 Implementation"]
        Features[lib/features/login/<br/>- data/<br/>- domain/<br/>- presentation/]
    end
    
    UI -->|import only<br/>NO MODIFY| Features
    Features -->|consume & wrap| App[Final App]
    
    style UI fill:#87CEEB
    style Features fill:#98FB98
    style App fill:#FFD700
```

---

## Lưu ý quan trọng

### Task 01:
- ⚠️ **Bắt buộc validate** trước khi chuyển sang Task 02
- ⚠️ **Vòng lặp feedback** nếu phát hiện lỗi
- ⚠️ Đảm bảo UI Flutter đúng **100% với Design System**
- ⚠️ **UI phải thuần túy**: Code trong `ui_generated/` chỉ chứa UI, **KHÔNG CÓ LOGIC**
- ⚠️ **Atomic Design**: Xây dựng từ atoms → molecules → organisms → screens
- 📦 **Output là template** để Task 02 clone, không phải final code

### Task 02:
- ⚠️ Tuân thủ **kiến trúc skill** của project Flutter
- ⚠️ Code phải **clean, maintainable, testable**
- ⚠️ Áp dụng **best practices** của Flutter
- 📋 **BƯỚC 1**: **CLONE** code từ `ui_generated/` sang `features/`
- ✏️ **BƯỚC 2**: **MODIFY** code đã clone để thêm:
  - HookRiverpod (HookConsumerWidget, ConsumerWidget)
  - Hooks (useEffect, useState, useTextEditingController, etc.)
  - State management (StateNotifier, Provider)
  - Business logic & validation
  - API integration & error handling
- ✅ **Full control** để modify UI nếu cần thiết
- 🔄 Nếu Design System thay đổi, **re-clone** từ `ui_generated/` mới

### Nguyên tắc Clone & Modify:
```
Task 01 (ui_generated/)       Task 02 (features/)
     ↓ Generate                     ↓ Clone code
  Pure UI (Template)             Pure UI (Copy)
     [READ ONLY]                    ↓ Add Logic
                              UI + HookRiverpod + Logic
                                   [FULL CONTROL]
```

### So sánh 2 approach:

| Tiêu chí | Import/Reference | Clone & Modify (✅ Đang dùng) |
|----------|------------------|-------------------------------|
| Dependency | Phụ thuộc ui_generated/ | Độc lập sau khi clone |
| Flexibility | Hạn chế sửa UI | Full control modify UI |
| Regenerate | Tự động update | Phải re-clone manually |
| Code duplication | Không | Có duplicate |
| Phù hợp với | Component library | Full app với logic phức tạp |

---

## Kết quả cuối cùng
✅ Login Screen hoàn chỉnh với:
- UI đẹp, đúng design
- Code structure rõ ràng
- Business logic hoàn chỉnh
- Sẵn sàng tích hợp vào app
