# Configuration Package

Package quản lý cấu hình môi trường (environment configuration) và flavors cho ứng dụng Flutter.

## 📋 Mục đích

Package này tập trung vào:

- **Environment Configuration**: Quản lý biến môi trường cho các môi trường khác nhau (dev, staging, production)
- **App Flavors**: Cấu hình cho các flavor của app (debug, release, profile)
- **Static Configuration**: Các cấu hình tĩnh không thay đổi runtime

## ⚠️ Quan trọng

**KHÔNG sử dụng package này trực tiếp cho Feature Flags hoặc Remote Config.**

- ✅ **Sử dụng `configuration`** cho: Environment variables, flavor configs, static app settings
- ❌ **KHÔNG sử dụng `configuration`** cho: Feature toggles, A/B testing, runtime config
- ✅ **Sử dụng `feature_flags`** package thay thế cho feature flags và remote config

## 📦 Exports

### Models

- `AppFlavor` - Enum và utility cho app flavors (dev, staging, production)
- `EnvironmentConfig` - Model chứa environment configuration

### Exceptions

- `ConfigurationException` - Exception cho configuration errors

## 🚀 Cách sử dụng

### 1. Environment Configuration

```dart
import 'package:configuration/configuration.dart';

// Định nghĩa environment config
class AppConfig {
  static EnvironmentConfig get current {
    switch (AppFlavor.current) {
      case AppFlavor.development:
        return EnvironmentConfig(
          apiBaseUrl: 'https://dev-api.example.com',
          enableLogging: true,
        );
      case AppFlavor.staging:
        return EnvironmentConfig(
          apiBaseUrl: 'https://staging-api.example.com',
          enableLogging: true,
        );
      case AppFlavor.production:
        return EnvironmentConfig(
          apiBaseUrl: 'https://api.example.com',
          enableLogging: false,
        );
    }
  }
}

// Sử dụng
final apiUrl = AppConfig.current.apiBaseUrl;
```

### 2. App Flavors

```dart
import 'package:configuration/configuration.dart';

// Khởi tạo flavor
void main() {
  AppFlavor.initialize(AppFlavor.development);
  runApp(MyApp());
}

// Kiểm tra flavor hiện tại
if (AppFlavor.current == AppFlavor.development) {
  // Enable debug features
}

// Lấy tên flavor
final flavorName = AppFlavor.current.name; // 'development'
```

## 🔧 Internal Components

### RemoteConfigService

**Lưu ý:** `RemoteConfigService` là internal service và không được export ra ngoài package.

- File: `lib/services/_remote_config_service.dart` (private)
- Chỉ sử dụng internally bởi `feature_flags` package
- **Không** sử dụng trực tiếp trong app code

## 📁 Package Structure

```
lib/
├── configuration.dart          # Main export file
├── exceptions/
│   └── configuration_exception.dart
├── models/
│   ├── app_flavor.dart
│   └── environment_config.dart
└── services/
    └── _remote_config_service.dart  # Internal only
```

## 🎯 Best Practices

### ✅ DO

- Sử dụng `configuration` cho static app settings
- Định nghĩa environment configs theo flavor
- Quản lý API URLs, timeout values, và các constant theo môi trường

### ❌ DON'T

- Import `RemoteConfigService` trực tiếp (nó là internal)
- Sử dụng package này cho feature flags hoặc A/B testing
- Mix runtime config với environment config

## 🔗 Related Packages

- **`feature_flags`** - Sử dụng cho feature toggles, A/B testing, và remote configuration
- **`core`** - Core utilities và extensions
- **`firebase_service`** - Firebase integration (được sử dụng internally)

## 📚 Dependencies

```yaml
dependencies:
  core:
    path: ../core
  core_domain:
    path: ../core_domain
  firebase_core: ^3.6.0
  firebase_remote_config: ^5.1.3  # Internal use only
  equatable: ^2.0.5
  flutter_dotenv: ^5.1.0
```

## 🏗️ Architecture Layer

- **Layer**: Infrastructure / Configuration
- **Purpose**: Environment and flavor management
- **Dependencies**: Core packages only
- **Used by**: All application packages

---

**Version:** 0.1.0  
**Maintained by:** Flutter Base Source Team
