import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    // Configure for web specifically
    clientId: kIsWeb 
        ? '686208327723-3m6mvip2nh9olk4dv2rft6f4ph47nma9.apps.googleusercontent.com' // web client ID
        : null,
    // Only request basic profile info to avoid People API dependency
    scopes: ['email', 'profile'],
  );

  // Stream to listen to authentication state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign in with email and password
  Future<UserCredential?> signInWithEmailAndPassword(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      print('Sign in error: $e');
      return null;
    }
  }

  // Register with email and password
  Future<UserCredential?> createUserWithEmailAndPassword(String email, String password) async {
    try {
      return await _auth.createUserWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      print('Registration error: $e');
      return null;
    }
  }

  // Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      print('Starting Google Sign-In process...');
      
      // For web, try to sign in silently first to avoid popup issues
      GoogleSignInAccount? googleUser;
      if (kIsWeb) {
        try {
          googleUser = await _googleSignIn.signInSilently();
          print('Silent sign-in successful: ${googleUser?.email}');
        } catch (e) {
          print('Silent sign-in failed, trying interactive: $e');
        }
      }
      
      // If silent sign-in failed or not on web, try interactive sign-in
      if (googleUser == null) {
        googleUser = await _googleSignIn.signIn();
      }
      
      if (googleUser == null) {
        print('User cancelled Google Sign-In');
        return null; // User cancelled the sign-in
      }

      print('Google user obtained: ${googleUser.email}');

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      
      print('Google auth tokens obtained');

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      print('Firebase credential created, signing in...');

      // Sign in to Firebase with the credential
      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      
      print('Firebase sign-in successful: ${userCredential.user?.email}');
      
      // Store user data in Firestore
      if (userCredential.user != null) {
        await _storeUserData(userCredential.user!);
      }

      return userCredential;
    } catch (e) {
      print('Google sign in error: $e');
      print('Error details: ${e.toString()}');
      
      // Provide more specific error handling
      if (e.toString().contains('People API')) {
        print('People API not enabled. Please enable it in Google Cloud Console.');
        print('Visit: https://console.developers.google.com/apis/api/people.googleapis.com/overview?project=686208327723');
      }
      
      return null;
    }
  }

  // Store user data in Firestore
  Future<void> _storeUserData(User user) async {
    try {
      print('Storing user data for: ${user.email}');
      final userDoc = FirebaseFirestore.instance.collection('users').doc(user.uid);
      
      // Check if user document already exists
      final docSnapshot = await userDoc.get();
      
      if (!docSnapshot.exists) {
        // Create new user document
        await userDoc.set({
          'uid': user.uid,
          'email': user.email,
          'displayName': user.displayName,
          'photoURL': user.photoURL,
          'onboardingComplete': false,
          'createdAt': FieldValue.serverTimestamp(),
          'lastLogin': FieldValue.serverTimestamp(),
        });
        print('New user document created');
      } else {
        // Update last login time
        await userDoc.update({
          'lastLogin': FieldValue.serverTimestamp(),
          'displayName': user.displayName,
          'photoURL': user.photoURL,
        });
        print('Existing user document updated');
      }
    } catch (e) {
      print('Error storing user data: $e');
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await Future.wait([
        _auth.signOut(),
        _googleSignIn.signOut(),
      ]);
    } catch (e) {
      print('Sign out error: $e');
    }
  }
} 