/// Firebase Authentication exports
library auth;

export 'package:firebase_auth/firebase_auth.dart'
    show
        User,
        UserCredential,
        AuthCredential,
        EmailAuthCredential,
        PhoneAuthCredential,
        AuthProvider,
        GoogleAuthProvider,
        FacebookAuthProvider,
        AppleAuthProvider,
        TwitterAuthProvider,
        GithubAuthProvider,
        FirebaseAuthException;

export 'firebase_auth_service.dart';
