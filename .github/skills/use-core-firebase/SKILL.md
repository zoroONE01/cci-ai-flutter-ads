---
name: use-core-firebase
description: 'Use the core_firebase package for Firebase services: authentication (email, Google, Apple, anonymous, custom token), analytics (events, screen views, user properties), crashlytics (error recording, crash reporting), Cloud Firestore (CRUD, queries, streams, batch, transactions), and FCM push notifications (token, topics, message handling). Use when: integrating Firebase into features.'
argument-hint: 'Which Firebase service you need (auth, analytics, crashlytics, firestore, messaging)'
user-invocable: true
---

# Core Firebase Package (`package:core_firebase`)

Clean wrappers around Firebase Auth, Analytics, Crashlytics, Firestore, and Messaging.

**Import:** `import 'package:core_firebase/core_firebase.dart';`

## When to Use

- Authenticating users (email/password, Google, Apple, anonymous, custom token)
- Tracking analytics events, screen views, user properties
- Recording crashes and non-fatal errors
- CRUD operations on Cloud Firestore collections/documents
- Handling push notifications (FCM tokens, topics, foreground/background messages)

## File Structure

```
core_firebase/lib/
├── core_firebase.dart       # Barrel export (also re-exports Firebase types)
├── auth/
│   └── firebase_auth_service.dart
├── analytics/
│   └── firebase_analytics_service.dart
├── crashlytics/
│   └── firebase_crashlytics_service.dart
├── firestore/
│   └── firestore_service.dart
└── messaging/
    └── firebase_messaging_service.dart
```

**Re-exported types:** `Firebase`, `User`, `UserCredential`, `AuthCredential`, `GoogleAuthProvider`, `AppleAuthProvider`, `FirebaseAuthException`, `FirebaseAnalytics`, `FirebaseAnalyticsObserver`, `FirebaseCrashlytics`, `FirebaseFirestore`, `FirebaseMessaging`, `RemoteMessage`, etc.

## API Quick Reference

### FirebaseAuthService

```dart
final authService = FirebaseAuthService();

// Auth state
authService.currentUser;                    // User?
authService.authStateChanges;               // Stream<User?>
authService.userChanges;                    // Stream<User?>

// Sign in
await authService.signInWithEmailAndPassword(email: email, password: password);
await authService.signInWithCustomToken(token);
await authService.signInAnonymously();
await authService.signInWithCredential(credential);

// Sign up
await authService.createUserWithEmailAndPassword(email: email, password: password);

// Password
await authService.sendPasswordResetEmail(email);
await authService.verifyPasswordResetCode(code);
await authService.confirmPasswordReset(code: code, newPassword: newPass);
await authService.updatePassword(newPassword);

// Email
await authService.sendEmailVerification();
await authService.updateEmail(newEmail);

// User management
await authService.reloadUser();
await authService.deleteUser();
await authService.signOut();
await authService.getIdToken(forceRefresh: false);  // String?

// Provider management
await authService.linkWithCredential(credential);
await authService.unlinkProvider(providerId);
await authService.reauthenticateWithCredential(credential);
```

### FirebaseAnalyticsService

```dart
final analytics = FirebaseAnalyticsService();

// Navigator observer for auto screen tracking
analytics.getAnalyticsObserver();  // Use in MaterialApp.navigatorObservers

// Custom events
await analytics.logEvent(name: 'purchase', parameters: {'item': 'Widget'});
await analytics.logScreenView(screenName: 'HomeScreen');

// Predefined events
await analytics.logLogin(loginMethod: 'email');
await analytics.logSignUp(signUpMethod: 'google');
await analytics.logPurchase(currency: 'USD', value: 9.99, transactionId: 'tx123');
await analytics.logAddToCart(itemId: 'id1', itemName: 'Widget', price: 9.99);
await analytics.logSearch('flutter');
await analytics.logShare(contentType: 'article', itemId: 'art1');

// User properties
await analytics.setUserId('user123');
await analytics.setUserProperty(name: 'plan', value: 'premium');

// Controls
await analytics.resetAnalyticsData();
await analytics.setAnalyticsCollectionEnabled(enabled: true);
await analytics.setSessionTimeoutDuration(Duration(minutes: 30));
```

### FirebaseCrashlyticsService

```dart
final crashlytics = FirebaseCrashlyticsService();

// Initialize (call once at startup)
await crashlytics.initialize();

// Record errors
await crashlytics.recordError(exception, stackTrace, fatal: false);
await crashlytics.recordFlutterError(errorDetails);

// Logging & metadata
await crashlytics.log('User clicked checkout');
await crashlytics.setUserIdentifier('user123');
await crashlytics.setCustomKey('cart_items', 5);

// Collection management
crashlytics.isCrashlyticsCollectionEnabled();
await crashlytics.setCrashlyticsCollectionEnabled(enabled: true);
await crashlytics.checkForUnsentReports();
await crashlytics.sendUnsentReports();
await crashlytics.deleteUnsentReports();
```

### FirestoreService

```dart
final firestore = FirestoreService();

// References
firestore.collection('users');          // CollectionReference
firestore.document('users/user123');    // DocumentReference

// Document CRUD
await firestore.getDocument('users/user123');
await firestore.setDocument('users/user123', {'name': 'John'}, merge: true);
await firestore.updateDocument('users/user123', {'name': 'Jane'});
await firestore.deleteDocument('users/user123');

// Collection operations
await firestore.getCollection('users');
await firestore.addDocument('users', {'name': 'John'});  // auto-ID

// Querying
firestore.query('users',
  field: 'age',
  isGreaterThan: 18,
  // Also: isEqualTo, isLessThan, arrayContains, whereIn, isNull, etc.
);

// Real-time streams
firestore.streamDocument('users/user123');   // Stream<DocumentSnapshot>
firestore.streamCollection('users');         // Stream<QuerySnapshot>

// Batch writes
final batch = firestore.batch();
batch.set(docRef, data);
batch.update(docRef, data);
batch.delete(docRef);
await batch.commit();

// Transactions
await firestore.runTransaction<void>((transaction) async {
  final doc = await transaction.get(docRef);
  transaction.update(docRef, {'count': doc.data()!['count'] + 1});
});

// Network/persistence
await firestore.enableNetwork();
await firestore.disableNetwork();
await firestore.clearPersistence();
```

### FirebaseMessagingService

```dart
final messaging = FirebaseMessagingService();

// Initialize with background handler
await messaging.initialize(
  onBackgroundMessage: firebaseMessagingBackgroundHandler,
);

// Permissions
final settings = await messaging.requestPermission();
final settings = await messaging.getNotificationSettings();

// Token
final String? token = await messaging.getToken();
messaging.onTokenRefresh.listen((newToken) => saveToken(newToken));
await messaging.deleteToken();

// Topics
await messaging.subscribeToTopic('news');
await messaging.unsubscribeFromTopic('news');

// Message handling
final RemoteMessage? initial = await messaging.getInitialMessage();  // App opened from terminated
messaging.onMessage.listen((msg) => handleForeground(msg));
messaging.onMessageOpenedApp.listen((msg) => handleTapFromBackground(msg));

// iOS presentation
await messaging.setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true);

// APNS (iOS)
final String? apns = await messaging.getAPNSToken();
```

## Common Patterns

### Initialize All Firebase at Startup

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Crashlytics
  final crashlytics = FirebaseCrashlyticsService();
  await crashlytics.initialize();
  FlutterError.onError = crashlytics.recordFlutterError;

  // Analytics
  final analytics = FirebaseAnalyticsService();

  runApp(MyApp(analytics: analytics));
}
```

### Use in Repository (Clean Architecture)

```dart
class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthService _authService;

  @override
  Future<Either<Failure, UserEntity>> signInWithEmailAndPassword({
    required EmailAddress email,
    required Password password,
  }) async {
    try {
      final credential = await _authService.signInWithEmailAndPassword(
        email: email.value,
        password: password.value,
      );
      return Right(UserModel.fromFirebase(credential.user!).toDomain());
    } on FirebaseAuthException catch (e) {
      return Left(_mapFirebaseError(e));
    }
  }
}
```

## Rules

- **ALWAYS** call `Firebase.initializeApp()` before using any service
- **ALWAYS** wrap Firebase calls in try/catch and return `Either<Failure, T>` in repositories
- **NEVER** use Firebase services directly in presentation layer — go through use cases
- **PREFER** dependency injection of services over direct instantiation
