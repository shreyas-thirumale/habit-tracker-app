import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  User? _user;
  bool _onboardingComplete = false;
  bool _isLoadingOnboarding = true;

  User? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get onboardingComplete => _onboardingComplete;
  bool get isLoadingOnboarding => _isLoadingOnboarding;

  AuthProvider() {
    _authService.authStateChanges.listen((User? user) {
      _user = user;
      if (user != null) {
        _loadOnboardingStatus();
      } else {
        _onboardingComplete = false;
        _isLoadingOnboarding = false;
        notifyListeners();
      }
    });
  }

  Future<void> _loadOnboardingStatus() async {
    if (_user == null) return;
    
    try {
      _isLoadingOnboarding = true;
      notifyListeners();
      
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_user!.uid)
          .get();
      
      _onboardingComplete = doc.data()?['onboardingComplete'] ?? false;
    } catch (e) {
      print('Error loading onboarding status: $e');
      _onboardingComplete = false;
    } finally {
      _isLoadingOnboarding = false;
      notifyListeners();
    }
  }

  Future<void> refreshOnboardingState() async {
    await _loadOnboardingStatus();
  }

  Future<bool> signInWithEmailAndPassword(String email, String password) async {
    final result = await _authService.signInWithEmailAndPassword(email, password);
    return result != null;
  }

  Future<bool> signInWithGoogle() async {
    final result = await _authService.signInWithGoogle();
    return result != null;
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }

  Future<void> setOnboardingComplete(bool complete) async {
    if (_user == null) return;
    
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(_user!.uid)
          .update({'onboardingComplete': complete});
      
      _onboardingComplete = complete;
      notifyListeners();
    } catch (e) {
      print('Error updating onboarding status: $e');
    }
  }
} 