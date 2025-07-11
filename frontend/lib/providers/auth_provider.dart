import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _onboardingComplete = false;

  AuthProvider() {
    _auth.authStateChanges().listen((user) async {
      _user = user;
      if (user != null) {
        // Fetch onboarding state from Firestore
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        _onboardingComplete = doc.data()?['onboardingComplete'] ?? false;
      } else {
        _onboardingComplete = false;
      }
      notifyListeners();
    });
  }

  User? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get onboardingComplete => _onboardingComplete;

  Future<void> refreshOnboardingState() async {
    if (_user != null) {
      final doc = await FirebaseFirestore.instance.collection('users').doc(_user!.uid).get();
      _onboardingComplete = doc.data()?['onboardingComplete'] ?? false;
      notifyListeners();
    }
  }
} 