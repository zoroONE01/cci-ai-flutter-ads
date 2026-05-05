import 'package:firebase_auth/firebase_auth.dart' as fb_auth;

/// Firebase authentication service
///
/// Provides authentication methods using Firebase Auth
/// Returns Either<Failure, T> following clean architecture patterns
class FirebaseAuthService {
  FirebaseAuthService({fb_auth.FirebaseAuth? firebaseAuth})
      : _firebaseAuth = firebaseAuth ?? fb_auth.FirebaseAuth.instance;
  final fb_auth.FirebaseAuth _firebaseAuth;

  /// Get current authenticated user
  fb_auth.User? get currentUser => _firebaseAuth.currentUser;

  /// Stream of authentication state changes
  Stream<fb_auth.User?> get authStateChanges =>
      _firebaseAuth.authStateChanges();

  /// Stream of user changes (including token refresh)
  Stream<fb_auth.User?> get userChanges => _firebaseAuth.userChanges();

  /// Sign in with email and password
  Future<fb_auth.UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on Exception {
      rethrow;
    }
  }

  /// Create user with email and password
  Future<fb_auth.UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on Exception {
      rethrow;
    }
  }

  /// Sign in with custom token
  Future<fb_auth.UserCredential> signInWithCustomToken(String token) async {
    try {
      return await _firebaseAuth.signInWithCustomToken(token);
    } on Exception {
      rethrow;
    }
  }

  /// Sign in anonymously
  Future<fb_auth.UserCredential> signInAnonymously() async {
    try {
      return await _firebaseAuth.signInAnonymously();
    } on Exception {
      rethrow;
    }
  }

  /// Sign in with credential (for Google, Apple, Facebook, etc.)
  Future<fb_auth.UserCredential> signInWithCredential(
    fb_auth.AuthCredential credential,
  ) async {
    try {
      return await _firebaseAuth.signInWithCredential(credential);
    } on Exception {
      rethrow;
    }
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on Exception {
      rethrow;
    }
  }

  /// Send email verification
  Future<void> sendEmailVerification() async {
    try {
      await _firebaseAuth.currentUser?.sendEmailVerification();
    } on Exception {
      rethrow;
    }
  }

  /// Verify password reset code
  Future<String> verifyPasswordResetCode(String code) async {
    try {
      return await _firebaseAuth.verifyPasswordResetCode(code);
    } on Exception {
      rethrow;
    }
  }

  /// Confirm password reset
  Future<void> confirmPasswordReset({
    required String code,
    required String newPassword,
  }) async {
    try {
      await _firebaseAuth.confirmPasswordReset(
        code: code,
        newPassword: newPassword,
      );
    } on Exception {
      rethrow;
    }
  }

  /// Update user password
  Future<void> updatePassword(String newPassword) async {
    try {
      await _firebaseAuth.currentUser?.updatePassword(newPassword);
    } on Exception {
      rethrow;
    }
  }

  /// Update user email
  Future<void> updateEmail(String newEmail) async {
    try {
      await _firebaseAuth.currentUser?.verifyBeforeUpdateEmail(newEmail);
    } on Exception {
      rethrow;
    }
  }

  /// Reload current user
  Future<void> reloadUser() async {
    try {
      await _firebaseAuth.currentUser?.reload();
    } on Exception {
      rethrow;
    }
  }

  /// Delete current user
  Future<void> deleteUser() async {
    try {
      await _firebaseAuth.currentUser?.delete();
    } on Exception {
      rethrow;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } on Exception {
      rethrow;
    }
  }

  /// Get ID token
  Future<String?> getIdToken({bool forceRefresh = false}) async {
    try {
      return await _firebaseAuth.currentUser?.getIdToken(forceRefresh);
    } on Exception {
      rethrow;
    }
  }

  /// Link with credential
  Future<fb_auth.UserCredential> linkWithCredential(
    fb_auth.AuthCredential credential,
  ) async {
    try {
      return await _firebaseAuth.currentUser!.linkWithCredential(credential);
    } on Exception {
      rethrow;
    }
  }

  /// Unlink provider
  Future<fb_auth.User> unlinkProvider(String providerId) async {
    try {
      return await _firebaseAuth.currentUser!.unlink(providerId);
    } on Exception {
      rethrow;
    }
  }

  /// Reauthenticate with credential
  Future<fb_auth.UserCredential> reauthenticateWithCredential(
    fb_auth.AuthCredential credential,
  ) async {
    try {
      return await _firebaseAuth.currentUser!
          .reauthenticateWithCredential(credential);
    } on Exception {
      rethrow;
    }
  }
}
