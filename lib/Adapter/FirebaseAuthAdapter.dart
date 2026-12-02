import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleSignInCancelledException implements Exception {
  const GoogleSignInCancelledException();
}

class FirebaseAuthAdapter {
  FirebaseAuthAdapter({FirebaseAuth? auth})
    : _auth = auth ?? FirebaseAuth.instance;

  static Future<void>? _googleSignInInitialization;

  final FirebaseAuth _auth;

  static Future<void> _initializeGoogleSignIn() =>
      _googleSignInInitialization ??= GoogleSignIn.instance.initialize();

  Stream<bool> get signedInChanges =>
      _auth.authStateChanges().map((user) => user != null);

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential> signInWithGoogle() async {
    await _initializeGoogleSignIn();

    try {
      final googleUser = await GoogleSignIn.instance.authenticate();
      final googleAuth = googleUser.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null) {
        throw StateError('Google did not return an ID token.');
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      return await _auth.signInWithCredential(credential);
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        throw const GoogleSignInCancelledException();
      }
      rethrow;
    }
  }

  Future<UserCredential> createAccount({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    try {
      await credential.user?.updateDisplayName(displayName.trim());
    } catch (_) {
      // Account creation succeeded; a profile-name update should not undo it.
    }

    return credential;
  }

  Future<void> signOut() async {
    final signedInWithGoogle =
        _auth.currentUser?.providerData.any(
          (provider) => provider.providerId == 'google.com',
        ) ??
        false;
    await _auth.signOut();

    if (!signedInWithGoogle) return;
    try {
      await _initializeGoogleSignIn();
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Firebase sign-out should still finish if Google sign-out fails.
    }
  }
}
