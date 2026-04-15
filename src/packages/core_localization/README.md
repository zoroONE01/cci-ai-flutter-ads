# Localization

Internationalization and localization support package for Flutter applications following Clean Architecture principles.

## Features

- 🌍 Multi-language support (English, Vietnamese)
- 📱 Type-safe translations with code generation
- 💾 Locale persistence
- 🎯 Clean Architecture compliant
- 🔧 Easy to extend with new languages
- 📝 Rich translation examples (plurals, dates, parameters)

## Supported Languages

- English (en)
- Vietnamese (vi)

## Getting Started

### 1. Add Package to Your App

In your app's `pubspec.yaml`:

```yaml
dependencies:
  localization:
    path: ../../packages/localization
```

### 2. Configure MaterialApp

```dart
import 'package:localization/localization.dart';
import 'package:localization/generated/l10n/app_localizations.dart';

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Add localization delegates
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...LocalizationDelegates.delegates,
      ],
      
      // Add supported locales
      supportedLocales: SupportedLocale.supportedLocales,
      
      // Optional: Set initial locale
      locale: const Locale('vi'),
      
      home: HomeScreen(),
    );
  }
}
```

### 3. Use Translations in Your Code

```dart
import 'package:flutter/material.dart';
import 'package:localization/localization.dart';
import 'package:localization/generated/l10n/app_localizations.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Access translations via context extension
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
      ),
      body: Column(
        children: [
          // Simple text
          Text(l10n.welcome),
          
          // Text with parameters
          Text(l10n.hello('John')),
          
          // Error messages
          Text(l10n.errorInvalidEmail),
          
          // Plurals
          Text(l10n.itemsCount(5)),
          
          // Dates
          Text(l10n.updatedAt(DateTime.now())),
        ],
      ),
    );
  }
}
```

## Locale Management

### Using LocaleService

```dart
import 'package:localization/localization.dart';

// Create locale service instance
final localeService = LocaleServiceImpl(
  saveLocale: (languageCode) async {
    // Save to storage (e.g., SharedPreferences)
    await prefs.setString('locale', languageCode);
  },
  loadLocale: () async {
    // Load from storage
    return prefs.getString('locale');
  },
  deleteLocale: () async {
    // Delete from storage
    await prefs.remove('locale');
  },
);

// Set locale
await localeService.setLocale(const Locale('vi'));

// Get saved locale
final savedLocale = await localeService.getSavedLocale();

// Get device locale
final deviceLocale = localeService.getDeviceLocale();

// Clear locale
await localeService.clearLocale();
```

### Change Language at Runtime

```dart
class LanguageSelector extends StatelessWidget {
  final LocaleService localeService;
  
  @override
  Widget build(BuildContext context) {
    return DropdownButton<SupportedLocale>(
      value: SupportedLocale.fromLocale(context.currentLocale),
      items: SupportedLocale.values.map((locale) {
        return DropdownMenuItem(
          value: locale,
          child: Text(locale.displayName),
        );
      }).toList(),
      onChanged: (locale) async {
        if (locale != null) {
          await localeService.setLocale(locale.locale);
          // Rebuild app with new locale
        }
      },
    );
  }
}
```

## Adding New Translations

### 1. Add to ARB Files

Edit `lib/l10n/app_en.arb`:

```json
{
  "myNewKey": "My New Translation",
  "@myNewKey": {
    "description": "Description of this translation"
  }
}
```

Edit `lib/l10n/app_vi.arb`:

```json
{
  "myNewKey": "Bản dịch mới của tôi",
  "@myNewKey": {
    "description": "Mô tả bản dịch này"
  }
}
```

### 2. Run Code Generation

```bash
cd src/packages/localization
flutter pub get
```

The translations will be automatically generated.

### 3. Use in Code

```dart
final l10n = AppLocalizations.of(context)!;
Text(l10n.myNewKey);
```

## Translation Examples

### Simple Text

```json
{
  "welcome": "Welcome"
}
```

```dart
Text(l10n.welcome)
```

### Text with Parameters

```json
{
  "hello": "Hello {name}",
  "@hello": {
    "placeholders": {
      "name": {
        "type": "String"
      }
    }
  }
}
```

```dart
Text(l10n.hello('John'))
```

### Plurals

```json
{
  "itemsCount": "{count, plural, =0{No items} =1{1 item} other{{count} items}}",
  "@itemsCount": {
    "placeholders": {
      "count": {
        "type": "int"
      }
    }
  }
}
```

```dart
Text(l10n.itemsCount(5)) // "5 items"
```

### Dates

```json
{
  "updatedAt": "Updated at {date}",
  "@updatedAt": {
    "placeholders": {
      "date": {
        "type": "DateTime",
        "format": "yMMMd"
      }
    }
  }
}
```

```dart
Text(l10n.updatedAt(DateTime.now())) // "Updated at Nov 5, 2025"
```

## Adding a New Language

### 1. Create ARB File

Create `lib/l10n/app_<language_code>.arb` (e.g., `app_ja.arb` for Japanese)

### 2. Add to SupportedLocale Enum

Edit `lib/models/supported_locale.dart`:

```dart
enum SupportedLocale {
  english(Locale('en'), 'English'),
  vietnamese(Locale('vi'), 'Tiếng Việt'),
  japanese(Locale('ja'), '日本語'), // Add new language
}
```

### 3. Run Code Generation

```bash
flutter pub get
```

## Project Structure

```
localization/
├── lib/
│   ├── generated/                    # Generated localization files (gitignored)
│   │   └── l10n/
│   │       ├── app_localizations.dart      # Main localization class
│   │       ├── app_localizations_en.dart   # English implementations
│   │       └── app_localizations_vi.dart   # Vietnamese implementations
│   ├── l10n/                         # Source ARB files
│   │   ├── app_en.arb               # English translations
│   │   └── app_vi.arb               # Vietnamese translations
│   ├── models/
│   │   └── supported_locale.dart    # Locale enum
│   ├── services/
│   │   ├── locale_service.dart         # Abstract service
│   │   └── locale_service_impl.dart    # Implementation
│   ├── extensions/
│   │   └── localization_extension.dart # Context extensions
│   └── localization.dart            # Main export file
├── l10n.yaml                        # L10n configuration
├── .gitignore                       # Ignores generated files
├── pubspec.yaml
└── README.md
```

## Best Practices

1. **Always use context for translations**

   ```dart
   final l10n = AppLocalizations.of(context)!;
   ```

2. **Add descriptions to all translations**

   ```json
   {
     "key": "Value",
     "@key": {
       "description": "Clear description of what this is for"
     }
   }
   ```

3. **Use type-safe parameters**

   ```json
   {
     "greeting": "Hello {name}",
     "@greeting": {
       "placeholders": {
         "name": {"type": "String"}
       }
     }
   }
   ```

4. **Keep translations in sync**
   - All ARB files should have the same keys
   - Run code generation after any changes

5. **Use meaningful key names**
   - ✅ `errorInvalidEmail`
   - ❌ `error1`

## Integration with State Management

### With Riverpod

```dart
final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  return LocaleNotifier(ref.read(localeServiceProvider));
});

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier(this._localeService) : super(const Locale('en')) {
    _init();
  }
  
  final LocaleService _localeService;
  
  Future<void> _init() async {
    final savedLocale = await _localeService.getSavedLocale();
    if (savedLocale != null) {
      state = savedLocale;
    }
  }
  
  Future<void> changeLocale(Locale locale) async {
    await _localeService.setLocale(locale);
    state = locale;
  }
}
```

### With BLoC

```dart
class LocaleBloc extends Bloc<LocaleEvent, LocaleState> {
  LocaleBloc(this._localeService) : super(LocaleInitial()) {
    on<ChangeLocale>(_onChangeLocale);
    on<LoadLocale>(_onLoadLocale);
  }
  
  final LocaleService _localeService;
  
  Future<void> _onChangeLocale(
    ChangeLocale event,
    Emitter<LocaleState> emit,
  ) async {
    await _localeService.setLocale(event.locale);
    emit(LocaleLoaded(event.locale));
  }
  
  Future<void> _onLoadLocale(
    LoadLocale event,
    Emitter<LocaleState> emit,
  ) async {
    final locale = await _localeService.getSavedLocale();
    if (locale != null) {
      emit(LocaleLoaded(locale));
    }
  }
}
```

## Available Translations

See the ARB files for all available translations:

- Common: `appName`, `welcome`, `hello`
- Auth: `login`, `logout`, `signUp`, `email`, `password`
- Actions: `submit`, `cancel`, `save`, `delete`, `edit`, `search`
- UI: `settings`, `profile`, `language`, `theme`, `darkMode`, `lightMode`
- States: `loading`, `error`, `success`, `retry`
- Buttons: `ok`, `yes`, `no`
- Errors: `errorInvalidEmail`, `errorPasswordTooShort`, `errorNetworkConnection`

## Troubleshooting

### Translations not found

Make sure you've run `flutter pub get` after adding/modifying ARB files.

### AppLocalizations not generated

Check that `l10n.yaml` exists and `flutter: generate: true` is in `pubspec.yaml`.

### Locale not persisting

Implement the storage functions properly in `LocaleServiceImpl`.

## Additional Resources

- [Flutter Internationalization Guide](https://docs.flutter.dev/development/accessibility-and-localization/internationalization)
- [ARB Format Specification](https://github.com/google/app-resource-bundle)
- [Intl Package Documentation](https://pub.dev/packages/intl)
