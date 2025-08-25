import 'package:frontend/services/auth_service.dart';
import 'package:frontend/services/logger.dart';

class UserService {
  late List<Map<String, dynamic>> _habits;
  late List<bool> _completed;
  bool _isLoading = true;
  bool _dataLoaded = false;
  Map<String, dynamic>? _userData;

  Future<void> loadUserData() async {
    try {
      final user = AuthService.user;
      if (user == null) {
        throw Exception('User not authenticated. Please log in again.');
      }

      Log.i('Current user: ${user.uid}');
      final docRef = AuthService.userDoc;
      final doc = await docRef.get();

      if (!doc.exists) {
        throw Exception('User data not found. Please complete onboarding.');
      }

      final data = doc.data() as Map<String, dynamic>? ?? {};
      Log.i('Firestore doc exists: ${doc.exists}');
      Log.i('Firestore user doc: $data');

      final String? lastCompleted = data['lastCompletedDate'] as String?;
      final today = DateTime.now();
      final habits = List<Map<String, dynamic>>.from(data['habits'] ?? []);

      bool needsReset = false;

      if (lastCompleted == null) {
        needsReset = true;
      } else {
        try {
          final lastDate = DateTime.parse(lastCompleted);
          needsReset =
              today.year != lastDate.year ||
              today.month != lastDate.month ||
              today.day != lastDate.day;
        } catch (e) {
          Log.e('Error parsing lastCompletedDate', e);
          needsReset = true;
        }
      }

      if (needsReset) {
        // Reset all checkboxes
        for (var habit in habits) {
          habit['completedToday'] = false;
        }

        // Save updated data back to Firestore
        try {
          await docRef.update({
            'habits': habits,
            'lastCompletedDate': today.toIso8601String(),
          });
        } catch (e) {
          Log.e('Error updating Firestore', e);
        }
      }

      // Initialize the data
      _habits = List<Map<String, dynamic>>.from(habits);
      // Initialize completedCount if missing
      for (var habit in _habits) {
        if (!habit.containsKey('completedCount')) {
          habit['completedCount'] = 0;
        }
      }
      _completed = _habits
          .map<bool>((h) => h['completedToday'] == true)
          .toList();
      _dataLoaded = true;

      _userData = {
        ...data,
        'habits': habits,
        'lastCompletedDate': today.toIso8601String(),
      };
      _isLoading = false;
    } catch (e) {
      Log.e('Error loading user data', e);
      Log.e('Failed to load data. Please check your connection and try again.');
      _isLoading = false;
    }
  }

  Future<void> updateHabitStatus(int index, bool value) async {
    try {
      if (value == true && _habits[index]['completedToday'] != true) {
        _habits[index]['completedCount'] =
            (_habits[index]['completedCount'] ?? 0) + 1;
      } else if (value == false && _habits[index]['completedToday'] == true) {
        if ((_habits[index]['completedCount'] ?? 0) > 0) {
          _habits[index]['completedCount'] =
              (_habits[index]['completedCount'] ?? 1) - 1;
        }
      }

      _completed[index] = value;
      _habits[index]['completedToday'] = value;

      final user = AuthService.user;
      if (user != null) {
        try {
          await AuthService.userDoc.update({
            'habits': _habits,
            'lastCompletedDate': DateTime.now().toIso8601String(),
          });

          try {
            final checkinsRef = AuthService.userDoc.collection('checkins');
            await checkinsRef.add({
              'habit': _habits[index]['title'],
              'completed': value,
              'timestamp': DateTime.now(),
            });
          } catch (e) {
            Log.e('Error adding checkin record', e);
          }
        } catch (e) {
          Log.e('Error updating Firestore', e);
          throw Exception('Failed to update habit');
        }
      }
    } catch (e) {
      Log.e('Error updating habit status', e);
      _completed[index] = !value;
      _habits[index]['completedToday'] = !value;
    }
  }

  // Organizes habits based on complete and incomplete
  void organizeHabits(
    List<int> completedHabitIndices,
    List<int> incompleteHabitIndices,
  ) {
    for (int i = 0; i < _habits.length; i++) {
      if (_completed[i]) {
        completedHabitIndices.add(i);
      } else {
        incompleteHabitIndices.add(i);
      }
    }
  }

  // Later, this could also sync with Firestore
  void deleteHabit(int index) {
    _habits.removeAt(index);
    _completed.removeAt(index);
  }

  void setDataLoaded(bool val) {
    _dataLoaded = val;
  }

  bool isDataLoaded() {
    return _dataLoaded;
  }

  List<bool> getCompleted() {
    return _completed;
  }

  List<Map<String, dynamic>> getHabits() {
    return _habits;
  }

  bool isLoading() {
    return _isLoading;
  }

  void setIsLoading(bool val) {
    _isLoading = val;
  }

  bool isHabitsEmpty() {
    if (_habits.isEmpty) {
      return true;
    }
    return false;
  }

  String getUserName() {
    return _userData?['name'] ?? 'Friend';
  }

  Map<String, dynamic>? getUserData() {
    return _userData;
  }
}
