import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfilePictureService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Available profile pictures from the picture directory
  static const List<String> availablePictures = [
    'cat.png',
    'donkey.png', 
    'monkey.png',
    'turtle.jpg',
  ];

  /// Get the current user's selected profile picture
  static Future<String?> getSelectedProfilePicture() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final doc = await _firestore.collection('users').doc(user.uid).get();
      return doc.data()?['selectedProfilePicture'] as String?;
    } catch (e) {
      print('Error getting selected profile picture: $e');
      return null;
    }
  }

  /// Update the user's selected profile picture
  static Future<void> updateSelectedProfilePicture(String pictureName) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      if (!availablePictures.contains(pictureName)) {
        throw Exception('Invalid picture selection');
      }

      await _firestore.collection('users').doc(user.uid).update({
        'selectedProfilePicture': pictureName,
        'profilePictureUpdatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating selected profile picture: $e');
      rethrow;
    }
  }

  /// Get the asset path for a profile picture
  static String getAssetPath(String pictureName) {
    return 'assets/pictures/$pictureName';
  }

  /// Check if a picture name is valid
  static bool isValidPicture(String pictureName) {
    return availablePictures.contains(pictureName);
  }
}
