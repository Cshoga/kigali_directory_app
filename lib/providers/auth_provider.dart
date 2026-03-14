import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthProvider extends ChangeNotifier {
  // This gives us access to Firebase Auth
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // The currently logged in user (null if nobody is logged in)
  User? _user;

  // Loading state — true while waiting for Firebase
  bool _isLoading = false;

  // Error message to show the user if something goes wrong
  String? _errorMessage;

  // These are "getters" — other screens read these values
  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _user != null;

  // This runs automatically when AuthProvider is created
  // It listens for login/logout changes from Firebase
  AuthProvider() {
    _auth.authStateChanges().listen((User? user) {
      _user = user;
      notifyListeners(); // tells all screens to rebuild
    });
  }

  // ── SIGN UP ─────────────────────────────────────────
  Future<bool> signUp(String email, String password) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      _isLoading = false;
      notifyListeners();
      return true; // success

    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _errorMessage = _friendlyError(e.code);
      notifyListeners();
      return false; // failed
    }
  }

  // ── SIGN IN ─────────────────────────────────────────
  Future<bool> signIn(String email, String password) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      _isLoading = false;
      notifyListeners();
      return true;

    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _errorMessage = _friendlyError(e.code);
      notifyListeners();
      return false;
    }
  }

  // ── SIGN OUT ─────────────────────────────────────────
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Turns Firebase error codes into readable messages
  String _friendlyError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}