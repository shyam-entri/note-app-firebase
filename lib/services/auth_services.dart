import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_sample/features/auth/login/ui/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthServices {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  bool _googleInitialized = false;

  // get current user
  User? get currentUser => _firebaseAuth.currentUser;

  // auth state changes
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  // google signin initialize
  Future<void> _ensureGoogleInitialized() async {
    if (!_googleInitialized) {
      await _googleSignIn.initialize();
      _googleInitialized = true;
    }
  }

  // sign in with email, password
  Future<UserCredential?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      UserCredential result = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return result;
    } catch (e) {
      throw 'An unexpected error occured: $e';
    }
  }

  // register
  Future<UserCredential?> registerWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential result = await _firebaseAuth
          .createUserWithEmailAndPassword(email: email, password: password);

      return result;
    } catch (e) {
      throw 'An unexpected error occured: $e';
    }
  }

  // logout
  Future<void> signOut(BuildContext context) async {
    try {
      await _firebaseAuth.signOut();

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen()),
        ModalRoute.withName('/'),
      );
    } catch (e) {
      throw 'Error signing out: $e';
    }
  }

  // google sign in
  Future<User?> signInWithGoogle() async {
    await _ensureGoogleInitialized();
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn
          .authenticate();

      if (googleUser == null) {
        return null; // User cancelled
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        //accessToken:
      );

      final UserCredential userCredential = await _firebaseAuth
          .signInWithCredential(credential);
      return userCredential.user;
    } catch (e) {
      throw 'Google sign in failed: $e';
    }
  }
}

// entri.app@gmail.com
// 909090

// user session active -> home screen
// user log out -> login screen
