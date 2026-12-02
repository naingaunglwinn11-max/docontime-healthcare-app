import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Sign in with Email and Password
  Future<String?> signInWithEmailAndPassword(String email, String password) async {
    try {
      // Attempt to sign in
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null; // No error, successful sign-in
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return 'No user found with that email address. Please check and try again.';
      } else if (e.code == 'wrong-password') {
        return 'Incorrect password. Please try again.';
      } else {
        return 'Wrong email or passwords';
      }
    } catch (e) {
      return 'Unexpected error occurred. Please check your internet connection or try again later.';
    }
  }

  /// Sign Up with Email and Password
  Future<String?> signUpWithEmailAndPassword(String email, String password) async {
    try {
      // Create a new user
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
      return null; // No error, successful sign-up
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        return 'The account already exists for that email address.';
      } else if (e.code == 'weak-password') {
        return 'The password provided is too weak. Please choose a stronger password.';
      } else {
        return 'An error occurred during sign-up. Please try again later.';
      }
    } catch (e) {
      return 'Unexpected error occurred during sign-up. Please try again later.';
    }
  }

  /// Sign Out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Check if User is Signed In
  User? get currentUser => _auth.currentUser;
}
