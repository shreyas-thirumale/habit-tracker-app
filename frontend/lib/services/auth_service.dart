import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'logger.dart';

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

  // Get current user (null-safe)
  static User? get user => FirebaseAuth.instance.currentUser;
  
  // Get current user ID (null-safe)
  static String? get uid => FirebaseAuth.instance.currentUser?.uid;
  
  // Get current user document reference
  static DocumentReference get userDoc => 
    FirebaseFirestore.instance.collection('users').doc(uid);
  
  // Get users collection reference
  static CollectionReference get usersCol => 
    FirebaseFirestore.instance.collection('users');

  // Sign in with email and password
  Future<UserCredential?> signInWithEmailAndPassword(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      Log.e('Sign in error', e);
      return null;
    }
  }

  // Register with email and password
  Future<UserCredential?> createUserWithEmailAndPassword(String email, String password) async {
    try {
      return await _auth.createUserWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      Log.e('Registration error', e);
      return null;
    }
  }

  // Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      Log.i('Starting Google Sign-In process...');
      
      // For web, try to sign in silently first to avoid popup issues
      GoogleSignInAccount? googleUser;
      if (kIsWeb) {
        try {
          googleUser = await _googleSignIn.signInSilently();
          Log.i('Silent sign-in successful: ${googleUser?.email}');
        } catch (e) {
          Log.w('Silent sign-in failed, trying interactive: $e');
        }
      }
      
      // If silent sign-in failed or not on web, try interactive sign-in
      if (googleUser == null) {
        googleUser = await _googleSignIn.signIn();
      }
      
      if (googleUser == null) {
        Log.i('User cancelled Google Sign-In');
        return null; // User cancelled the sign-in
      }

      Log.i('Google user obtained: ${googleUser.email}');

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      
      Log.i('Google auth tokens obtained');

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      Log.i('Firebase credential created, signing in...');

      // Sign in to Firebase with the credential
      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      
      Log.i('Firebase sign-in successful: ${userCredential.user?.email}');
      
      // Store user data in Firestore
      if (userCredential.user != null) {
        await _storeUserData(userCredential.user!);
      }

      return userCredential;
    } catch (e) {
      Log.e('Google sign in error', e);
      
      // Provide more specific error handling
      if (e.toString().contains('People API')) {
        Log.w('People API not enabled. Please enable it in Google Cloud Console.');
        Log.w('Visit: https://console.developers.google.com/apis/api/people.googleapis.com/overview?project=686208327723');
      }
      
      return null;
    }
  }

  // Store user data in Firestore
  Future<void> _storeUserData(User user) async {
    try {
      Log.i('Storing user data for: ${user.email}');
      final userDoc = AuthService.userDoc;
      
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
        Log.i('New user document created');
      } else {
        // Update last login time
        await userDoc.update({
          'lastLogin': FieldValue.serverTimestamp(),
          'displayName': user.displayName,
          'photoURL': user.photoURL,
        });
        Log.i('Existing user document updated');
      }
    } catch (e) {
      Log.e('Error storing user data', e);
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await Future.wait([
        _auth.signOut(),
        _googleSignIn.signOut(),
      ]);
      Log.i('User signed out successfully');
    } catch (e) {
      Log.e('Sign out error', e);
    }
  }
} 