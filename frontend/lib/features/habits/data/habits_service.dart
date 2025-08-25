import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/services/logger.dart';

class HabitsService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Update a habit in Firestore
  static Future<void> updateHabit(String habitId, Map<String, dynamic> updates) async {
    try {
      final userDoc = AuthService.userDoc;
      if (userDoc == null) {
        throw Exception('User not authenticated');
      }

      await userDoc.collection('habits').doc(habitId).update(updates);
      Log.i('Habit updated successfully: $habitId');
    } catch (e) {
      Log.e('Error updating habit: $habitId', e);
      rethrow;
    }
  }

  /// Delete a habit from Firestore
  static Future<void> deleteHabit(String habitId) async {
    try {
      final userDoc = AuthService.userDoc;
      if (userDoc == null) {
        throw Exception('User not authenticated');
      }

      await userDoc.collection('habits').doc(habitId).delete();
      Log.i('Habit deleted successfully: $habitId');
    } catch (e) {
      Log.e('Error deleting habit: $habitId', e);
      rethrow;
    }
  }

  /// Get all habits for the current user
  static Future<List<Map<String, dynamic>>> getHabits() async {
    try {
      final userDoc = AuthService.userDoc;
      if (userDoc == null) {
        throw Exception('User not authenticated');
      }

      final snapshot = await userDoc.collection('habits').get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      Log.e('Error getting habits', e);
      rethrow;
    }
  }

  /// Get completed days for a habit
  static Future<Set<String>> getCompletedDays(String habitId) async {
    try {
      final userDoc = AuthService.userDoc;
      if (userDoc == null) {
        throw Exception('User not authenticated');
      }

      final now = DateTime.now();
      final since = now.subtract(const Duration(days: 60));
      
      final snapshot = await userDoc
          .collection('checkins')
          .where('habitId', isEqualTo: habitId)
          .where('completed', isEqualTo: true)
          .where('timestamp', isGreaterThanOrEqualTo: since)
          .get();

      final Set<String> completedDays = {};
      for (final doc in snapshot.docs) {
        final timestamp = doc['timestamp'];
        DateTime date;
        if (timestamp is Timestamp) {
          date = timestamp.toDate();
        } else if (timestamp is DateTime) {
          date = timestamp;
        } else {
          continue;
        }
        
        final dayKey = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
        completedDays.add(dayKey);
      }

      return completedDays;
    } catch (e) {
      Log.e('Error getting completed days for habit: $habitId', e);
      return {};
    }
  }
}
