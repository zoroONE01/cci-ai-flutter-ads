# Changelog

All notable changes to this project will be documented in this file.

## [0.0.1] - 2025-11-05

### Added

- Initial implementation of localization package
- Support for English and Vietnamese languages
- `SupportedLocale` enum for type-safe locale management
- `LocaleService` abstract class for locale operations
- `LocaleServiceImpl` for locale persistence
- Extension methods for easy access to localizations
- Comprehensive ARB files with common translations:
  - Authentication (login, signup, password)
  - Common actions (save, cancel, delete, edit)
  - UI elements (settings, profile, theme)
  - Error messages (validation, network, server)
  - Plurals and date formatting examples
- Code generation support with flutter_localizations

### Changed

- **Restructured file organization**: Moved generated localization files to `lib/generated/l10n/` to separate from source ARB files
- Added `.gitignore` to exclude generated files from version control
- Updated imports to use package imports instead of relative imports

### Features

- Type-safe translations with parameters
- Plural support
- Date formatting
- RTL/LTR direction detection
- Device locale detection
- Locale persistence support
