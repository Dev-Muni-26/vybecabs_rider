import 'package:firebase_auth/firebase_auth.dart';

/// Wraps FirebaseAuth. This project uses EMAIL/PASSWORD auth (see README
/// for why — phone OTP needs SHA-1/Play Integrity setup that's overkill
/// for a 2-day assignment demo). Swapping to phone OTP later only means
/// changing this class; the BLoC and UI don't care how auth happens.
class AuthRepository {
  final FirebaseAuth _firebaseAuth;

  AuthRepository({FirebaseAuth? firebaseAuth})
      : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  User? get currentUser => _firebaseAuth.currentUser;

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Assignment doesn't require a separate sign-up screen, but sign-in
  /// will fail on a first-ever run with no account — this makes the demo
  /// self-contained: try sign-in, fall back to creating the account.
  Future<UserCredential> signInOrRegister({
    required String email,
    required String password,
  }) async {
    try {
      return await signIn(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        return _firebaseAuth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      }
      rethrow;
    }
  }

  Future<void> signOut() => _firebaseAuth.signOut();
}
