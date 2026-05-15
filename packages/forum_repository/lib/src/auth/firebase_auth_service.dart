import 'package:firebase_auth/firebase_auth.dart';
import '../models/auth_user.dart';

// 📚 Single-responsibility helper: owns ALL Firebase Auth operations.
// FirebaseForumRepository delegates to this class so auth logic stays
// separate from Firestore logic — easier to test and reason about independently.
class FirebaseAuthService {
  // 📚 FirebaseAuth.instance is a singleton provided by the firebase_auth package.
  // We store it in a final field so tests could pass a fake instance (advanced).
  final FirebaseAuth _auth;

  FirebaseAuthService({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;

  // 📚 Stream<AuthUser?> — maps Firebase's own User? stream to our AuthUser? model.
  // We never expose Firebase's User type outside this package; the BLoC only sees AuthUser.
  // The stream emits: AuthUser when logged in, null when logged out.
  Stream<AuthUser?> get authStateChanges {
    return _auth.authStateChanges().map((firebaseUser) {
      if (firebaseUser == null) return null;
      return AuthUser(
        uid: firebaseUser.uid,
        email: firebaseUser.email ?? '',
        // 📚 displayName can be null if the user hasn't set one yet.
        displayName: firebaseUser.displayName ?? 'Anonymous',
      );
    });
  }

  // 📚 createUserWithEmailAndPassword throws FirebaseAuthException on failure.
  // We re-throw after updating the display name so the BLoC catches a single error.
  Future<void> signUp(
      String email, String password, String displayName) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      // 📚 updateDisplayName writes the name to Firebase Auth's user profile.
      // Without this, firebaseUser.displayName would be null after sign-up.
      await credential.user!.updateDisplayName(displayName);
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Sign up failed.');
    }
  }

  Future<void> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      // 📚 We catch FirebaseAuthException HERE and rethrow as a plain Exception.
      // This means the BLoC never needs to import firebase_auth to read .code or .message.
      // The BLoC layer stays decoupled from the Firebase SDK — it just sees Exception.
      throw Exception(e.message ?? 'Sign in failed.');
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // 📚 currentUser is a synchronous getter — returns the cached user or null.
  // Used by the repository to get authorName/authorUid when creating topics/replies.
  User? get currentUser => _auth.currentUser;
}
