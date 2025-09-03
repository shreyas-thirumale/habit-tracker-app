import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  static final _auth = FirebaseAuth.instance;
  static final _firestore = FirebaseFirestore.instance;

  /// Returns the current user's DocumentReference
  static DocumentReference get userDoc =>
      _firestore.collection('users').doc(_auth.currentUser!.uid);

  /// Fetches the current user's profile as a Map
  static Future<Map<String, dynamic>> getProfile() async {
    final user = _auth.currentUser;
    if (user == null) return {};

    final doc = await userDoc.get();
    if (!doc.exists) return {};

    return doc.data() as Map<String, dynamic>;
  }

  /// Gets the user's display name
  static Future<String> getName() async {
    final profile = await getProfile();
    String name =
        (profile['name'] as String?) ??
        (profile['displayName'] as String?) ??
        '';
    if (name.trim().isEmpty) {
      // Fallback to FirebaseAuth displayName
      name = FirebaseAuth.instance.currentUser?.displayName?.trim() ?? '';
    }
    return name;
  }

  /// Updates the user's name
  static Future<void> updateName(String newName) async {
    await userDoc.update({'name': newName});
  }

  /// Fetches the user's email
  static String? getEmail() {
    return _auth.currentUser?.email ?? FirebaseAuth.instance.currentUser?.email;
  }

  /// Streams the user profile in real-time
  static Stream<Map<String, dynamic>> profileStream() {
    return userDoc.snapshots().map((doc) {
      final data = doc.data();
      if (data == null) return <String, dynamic>{};
      return data as Map<String, dynamic>;
    });
  }

  // daily check in
  static Future<void> checkAndUpdateLoginStreak() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final docRef = userDoc;
    final doc = await docRef.get();
    final data = doc.data() as Map<String, dynamic>? ?? {};

    final now = DateTime.now();
    final todayKey =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    final lastLoginDateStr = data['lastLoginDate'] as String?;
    final streak = (data['loginStreak'] as int?) ?? 0;

    DateTime? lastLoginDate;
    if (lastLoginDateStr != null) {
      lastLoginDate = DateTime.tryParse(lastLoginDateStr);
    }

    bool isConsecutive = false;
    if (lastLoginDate != null) {
      final diff = now.difference(lastLoginDate).inDays;
      if (diff == 1) {
        isConsecutive = true;
      } else if (diff == 0) {
        // Already logged in today, do nothing
        return;
      } else {
        // Missed a day, reset streak
        await docRef.update({
          'loginStreak': 1,
          'lastLoginDate': now.toIso8601String(),
        });
        return;
      }
    }

    if (isConsecutive || lastLoginDate == null) {
      final newStreak = (lastLoginDate == null) ? 1 : streak + 1;
      await docRef.update({
        'loginStreak': newStreak,
        'lastLoginDate': now.toIso8601String(),
      });
    }
  }

  /// Gets the current login streak for the user
  static Future<int> getLoginStreak() async {
    final user = _auth.currentUser;
    if (user == null) return 0;
    final doc = await userDoc.get();
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return (data['loginStreak'] as int?) ?? 0;
  }
}
