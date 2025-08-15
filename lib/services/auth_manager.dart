import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firestore_service.dart';
import '../globals.dart';

class AuthManager extends ChangeNotifier {
  static final AuthManager _instance = AuthManager._internal();
  factory AuthManager() => _instance;
  AuthManager._internal() {
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  User? _currentUser;
  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  Future<String?> signUpWithEmail(String email, String password) async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await firestoreService.createUserProfile(userCredential.user!);
      return null; // Success
    } on FirebaseAuthException catch (e) {
      return _formatAuthError(e.code);
    }
  }

  Future<String?> signInWithEmail(String email, String password) async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return null; // Success
    } on FirebaseAuthException catch (e) {
      return _formatAuthError(e.code);
    }
  }

  Future<String?> sendPasswordResetEmail(String email) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      return null; // Success
    } on FirebaseAuthException catch (e) {
      return _formatAuthError(e.code);
    }
  }

  Future<String?> changePassword(String newPassword) async {
    if (_currentUser == null) {
      return "You must be logged in to change your password.";
    }
    try {
      await _currentUser!.updatePassword(newPassword);
      return null; // Success
    } on FirebaseAuthException catch (e) {
      return _formatAuthError(e.code);
    }
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
  }

  String _formatAuthError(String code) {
    switch (code) {
      case 'invalid-credential':
        return 'Invalid email or password. Please try again.';
      case 'weak-password':
        return 'Password is too weak. Please use at least 6 characters.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'requires-recent-login':
        return 'This action requires a recent login. Please log out and sign in again.';
      default:
        return 'An unknown error occurred. Please try again.';
    }
  }
}
