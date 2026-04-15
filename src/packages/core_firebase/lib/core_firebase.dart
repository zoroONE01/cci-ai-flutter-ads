/// Firebase integration layer for Flutter Base Source
///
/// Provides services for:
/// - Authentication (Email/Password, Google, Apple, etc.)
/// - Analytics and event tracking
/// - Crash reporting
/// - Push notifications
/// - Cloud Firestore database
library;

// Core Firebase initialization
export 'package:firebase_core/firebase_core.dart' show Firebase;

export 'analytics/analytics.dart';
// Services
export 'auth/auth.dart';
export 'crashlytics/crashlytics.dart';
export 'firestore/firestore.dart';
export 'messaging/messaging.dart';
// Models
export 'models/models.dart';
