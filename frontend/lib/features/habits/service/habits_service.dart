import 'package:frontend/services/logger.dart';
import 'package:frontend/services/auth_service.dart';

class HabitService {
  static final HabitService _instance = HabitService._internal();
  factory HabitService() => _instance;
  HabitService._internal();
  
  late List<Map<String, dynamic>> _habits;
  late List<bool> _completed;

  bool isLoading = true;
  bool dataLoaded = false;
  double _todayProgress = 0.0;
  String? _errorMessage;

  // GETTERS
  List<Map<String, dynamic>> getHabits() => _habits;
  List<bool> getCompleted() => _completed;
  double getTodayProgress() => _todayProgress;
  bool getIsLoading() => isLoading;
  bool getDataLoaded() => dataLoaded;
  String? getErrorMessage() => _errorMessage;

  // SETTERS
  void setIsLoading(bool x) => isLoading = x;
  void setIsDataLoaded(bool x) => dataLoaded = x;
  void setErrorMessage(String? msg) => _errorMessage = msg;

  // Recalculate today's progress
  void recalcTodayProgress() {
    if (isLoading || !dataLoaded || _habits.isEmpty) {
      _todayProgress = 0;
    } else {
      final done = _completed.where((c) => c).length;
      _todayProgress = (done / _habits.length).clamp(0.0, 1.0);
    }
  }

  // Load user data and handle daily reset
  Future<void> loadUserData() async {
    setIsLoading(true);

    final user = AuthService.user;
    if (user == null) {
      setErrorMessage('User not authenticated. Please log in again.');
      setIsLoading(false);
      return;
    }

    final docRef = AuthService.userDoc;
    final doc = await docRef.get();

    if (!doc.exists) {
      setErrorMessage('User data not found. Please complete onboarding.');
      setIsLoading(false);
      return;
    }

    final data = doc.data() as Map<String, dynamic>? ?? {};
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
      } catch (_) {
        needsReset = true;
      }
    }

    if (needsReset) {
      for (var habit in habits) {
        // Ensure streak is an int and not null
        int streak = 0;
        if (habit['streak'] is int) {
          streak = habit['streak'];
        } else if (habit['streak'] is String) {
          streak = int.tryParse(habit['streak']) ?? 0;
        }
        if (habit['completedToday'] == true) {
          streak += 1;
        } else {
          streak = 0;
        }
        habit['streak'] = streak;
        habit['completedToday'] = false;
        habit['redeemed'] = false;
      }

      try {
        await docRef.update({
          'habits': habits,
          'lastCompletedDate': today.toIso8601String(),
        });
      } catch (e) {
        Log.e('Error updating Firestore during daily reset', e);
      }
    }

    // Fill in missing fields
    for (var habit in habits) {
      habit['completedCount'] ??= 0;
      habit['redeemed'] ??= false;
      habit['optional'] ??= false;
      habit['streak'] ??= 0;
    }

    _habits = habits;
    _completed = habits.map((h) => h['completedToday'] == true).toList();

    recalcTodayProgress();
    setIsDataLoaded(true);
    setIsLoading(false);
  }

  // Update a single habit's redeemed flag
  Future<void> updateHabitRedeemed(int index, bool redeemed) async {
    if (index < 0 || index >= _habits.length) return;
    _habits[index]['redeemed'] = redeemed;
    await AuthService.userDoc.update({'habits': _habits});
  }

  // Update a single habit's completedToday flag
  void updateHabitCompleted(int index, bool value) {
    if (index < 0 || index >= _habits.length) return;
    _completed[index] = value;
    _habits[index]['completedToday'] = value;
    recalcTodayProgress();
  }

  double getTodaysProgressBar() {
    return _todayProgress;
  }

  void setTodayProgressBar(double val) {
    _todayProgress = val;
  }
}
