---
name: use-core-localization
description: 'Use the core_localization package for internationalization (i18n), translations, locale management, and multi-language support. Use when: adding translatable strings, using context.l10n, switching app language, adding new locale, creating ARB translation files, setting up MaterialApp localization delegates, persisting locale preference.'
argument-hint: 'What localization feature you need (add strings, switch locale, setup delegates, add language)'
user-invocable: true
---

# Core Localization Package (`package:core_localization`)

Internationalization with ARB-based translations, locale persistence, and context extensions.

**Import:** `import 'package:core_localization/core_localization.dart';`

## When to Use

- Displaying translated strings in UI
- Adding new translatable strings (with parameters, plurals, dates)
- Switching app language at runtime
- Persisting user locale preference
- Setting up localization delegates in MaterialApp
- Adding a new language

## File Structure

```
core_localization/lib/
├── core_localization.dart                 # Barrel export
├── extensions/
│   └── localization_extension.dart        # context.l10n, context.currentLocale, delegates
├── gen/                                   # Generated (DO NOT EDIT)
│   ├── app_localizations.dart             # Abstract class + delegate
│   ├── app_localizations_en.dart          # English
│   └── app_localizations_vi.dart          # Vietnamese
├── l10n/                                  # Source translations (EDIT THESE)
│   ├── app_en.arb                         # English strings
│   └── app_vi.arb                         # Vietnamese strings
├── models/
│   └── supported_locale.dart              # SupportedLocale enum
└── services/
    ├── locale_service.dart                # Abstract service
    └── locale_service_impl.dart           # Implementation with injected storage
```

**Supported languages:** English (`en`), Vietnamese (`vi`)

## Setup in MaterialApp

```dart
MaterialApp(
  localizationsDelegates: LocalizationDelegates.delegates,
  supportedLocales: SupportedLocale.supportedLocales,
  locale: currentLocale,  // Optional: override device locale
  home: const MyApp(),
);
```

## Using Translations in Widgets

```dart
// Extension method (PREFERRED)
Text(context.l10n.appName);
Text(context.l10n.hello('John'));
Text(context.l10n.itemsCount(5));

// Or static method
Text(AppLocalizations.of(context).appName);

// Current locale info
final Locale locale = context.currentLocale;
final bool isRtl = context.isRTL;
final bool isLtr = context.isLTR;
```

## Available String Categories (60+ keys)

| Category | Example Keys |
|----------|-------------|
| **App** | `appName`, `welcomeToBaseApp`, `baseAppDescription` |
| **Auth** | `login`, `logout`, `signUp`, `email`, `password`, `confirmPassword`, `forgotPassword` |
| **Form Errors** | `errorInvalidEmail`, `errorPasswordTooShort(minLength)`, `errorPasswordsDoNotMatch`, `errorRequiredField` |
| **Common UI** | `welcome`, `hello(name)`, `search`, `settings`, `profile`, `language`, `theme`, `darkMode`, `lightMode` |
| **Actions** | `submit`, `cancel`, `save`, `delete`, `edit`, `retry`, `ok`, `yes`, `no` |
| **Status** | `loading`, `error`, `success`, `confirmDelete` |
| **Network Errors** | `errorNetworkConnection`, `errorServerError`, `errorUnauthorized` |
| **Plural/Date** | `itemsCount(count)`, `updatedAt(date)` |

## Adding New Strings

### Step 1: Edit ARB source files

**`lib/l10n/app_en.arb`** (template — all keys must be here):
```json
{
  "myNewString": "My new string",
  "@myNewString": {
    "description": "Description for translators"
  }
}
```

**`lib/l10n/app_vi.arb`:**
```json
{
  "myNewString": "Chuỗi mới của tôi"
}
```

### Step 2: Run code generation

```bash
make build
# or
make watch
```

### Step 3: Use in code

```dart
Text(context.l10n.myNewString);
```

### ARB Patterns

**Simple string:**
```json
{
  "greeting": "Hello!",
  "@greeting": { "description": "Generic greeting" }
}
```

**With parameter:**
```json
{
  "hello": "Hello {name}",
  "@hello": {
    "description": "Personalized greeting",
    "placeholders": {
      "name": { "type": "String", "example": "Alice" }
    }
  }
}
```

**Plural:**
```json
{
  "itemCount": "{count, plural, =0{No items} =1{One item} other{{count} items}}",
  "@itemCount": {
    "placeholders": {
      "count": { "type": "int" }
    }
  }
}
```

**Date:**
```json
{
  "updatedAt": "Updated {date}",
  "@updatedAt": {
    "placeholders": {
      "date": { "type": "DateTime", "format": "yMMMd" }
    }
  }
}
```

## SupportedLocale Enum

```dart
SupportedLocale.english;    // Locale('en'), 'English'
SupportedLocale.vietnamese;  // Locale('vi'), 'Tiếng Việt'

SupportedLocale.supportedLocales;          // [Locale('en'), Locale('vi')]
SupportedLocale.isSupported(Locale('en')); // true
SupportedLocale.fromLanguageCode('vi');    // SupportedLocale.vietnamese
SupportedLocale.fromLocale(Locale('en'));  // SupportedLocale.english
```

## Locale Persistence

```dart
// Create service with injected storage
final localeService = LocaleServiceImpl(
  saveLocale: (code) => secureStorage.write(key: 'locale', value: code),
  loadLocale: () => secureStorage.read(key: 'locale'),
  deleteLocale: () => secureStorage.delete(key: 'locale'),
);

// Change locale
await localeService.setLocale(Locale('vi'));

// Load saved locale on startup
final Locale? saved = await localeService.getSavedLocale();

// Get device locale as fallback
final Locale device = localeService.getDeviceLocale();

// Clear saved preference (revert to device locale)
await localeService.clearLocale();
```

## Adding a New Language

1. Create `lib/l10n/app_XX.arb` with same keys as `app_en.arb`
2. Add new value to `SupportedLocale` enum in `lib/models/supported_locale.dart`
3. Run `make build` to generate `app_localizations_xx.dart`
4. Update `lookupAppLocalizations` in generated code if needed

## Rules

- **ALWAYS** add `@keyName` metadata with description in the template ARB (`app_en.arb`)
- **ALWAYS** keep all ARB files in sync (same keys)
- **NEVER** edit files in `lib/gen/` — they are auto-generated
- **ALWAYS** use `context.l10n.keyName` — never hardcode user-facing strings
- **ALWAYS** run `make build` after modifying ARB files
- **USE** camelCase for ARB keys
