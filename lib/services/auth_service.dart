import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static final _fa = FirebaseAuth.instance;

  static Future<UserCredential> signIn({
    required String email,
    required String password,
  }) =>
      _fa.signInWithEmailAndPassword(email: email, password: password);

  static Future<UserCredential> createEmailUser(
          String email, String password) =>
      _fa.createUserWithEmailAndPassword(email: email, password: password);

  static Future<void> linkPhone(User user,
          {required String verId, required String smsCode}) =>
      user.linkWithCredential(
        PhoneAuthProvider.credential(
          verificationId: verId,
          smsCode: smsCode,
        ),
      );

  static Future<void> sendPasswordReset(String email) =>
      _fa.sendPasswordResetEmail(email: email);

  static Stream<User?> authState() => _fa.authStateChanges();
  static Future<void> signOut() => _fa.signOut();
}
