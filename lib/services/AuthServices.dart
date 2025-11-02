import 'package:firebase_auth/firebase_auth.dart';

class AuthServices {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Đăng ký tài khoản
  Future<Map<String, dynamic>> signUp(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
      );

      User? user = userCredential.user;

      return {"user": user}; 
    } on FirebaseAuthException catch (e) {
      return {"error": e.message ?? "Đăng ký thất bại"};
    }
  }

  /// Đăng nhập tài khoản
  Future<Map<String, dynamic>> signIn(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password
      );

      return {"user": userCredential.user};
    } on FirebaseAuthException catch (e) {
      return {"error": e.message ?? "Đăng nhập thất bại"};
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
