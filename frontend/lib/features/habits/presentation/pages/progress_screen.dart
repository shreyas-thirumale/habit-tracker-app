import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:frontend/base.dart';
import 'package:frontend/routes/routes.dart';
import 'package:frontend/shared_components/bottom_nav_bar.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/services/navigation_service.dart';
import '../widgets/stat_card.dart';
import '../widgets/weekly_progress_card.dart';
import '../widgets/calendar_progress_card.dart';
import '../widgets/habits_comparison_section.dart';
import '../widgets/motivational_card.dart';
import 'package:frontend/shared_components/section_header.dart';
import 'dart:ui';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen>
    with WidgetsBindingObserver {
  int _currentStreak = 0;
  int _longestStreak = 0;
  int _missedDays = 0;
  bool _loading = true;
  String? _errorMessage;

  List<Map<String, dynamic>> _habits = [];
  List<Map<String, dynamic>> _completedTodayHabits = [];
  List<Map<String, dynamic>> _uncompletedTodayHabits = [];
  Map<String, int> _habitCompletions =
      {}; // habitTitle -> completions this week
  Map<String, int> _habitTarget =
      {}; // habitTitle -> target completions this week

  // weekly completion tracking variables
  int _weeklyCompletedHabits = 0;
  int _weeklyTotalHabits = 0;
  double _weeklyCompletionRate = 0.0;

  // Add calendar-related variables
  Map<String, List<String>> _dailyHabitCompletions =
      {}; // dateKey -> list of completed habit titles
  Map<String, DateTime> _calendarDays = {}; // dateKey -> DateTime object

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _fetchStreak();
    _fetchProgressData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fetchProgressData();
  }

  // Add method to refresh data when returning to screen
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      _fetchProgressData();
      _fetchDailyCheckins(); // Add this line to refresh calendar data
    }
  }

  Future<void> _fetchStreak() async {
    final user = AuthService.user;
    if (user == null) {
      setState(() {
        _loading = false;
        _errorMessage = 'You must be signed in to view your progress.';
      });
      return;
    }
    try {
      // Fetch user profile to get account creation date
      final userDoc = await AuthService.userDoc.get();
      final createdAt =
          (userDoc.data() as Map<String, dynamic>?)?['createdAt'] as Timestamp?;
      final checkinsSnap = await AuthService.userDoc
          .collection('checkins')
          .orderBy('timestamp', descending: false)
          .get();
      final now = DateTime.now();
      Set<String> days = {};
      DateTime? firstCheckinDate;
      for (var doc in checkinsSnap.docs) {
        // Only count days with at least one completed habit
        final completed = doc['completed'] as bool?;
        if (completed != true) continue;

        final ts = doc['timestamp'] as Timestamp?;
        if (ts == null) continue;
        final dt = ts.toDate();
        days.add("${dt.year}-${dt.month}-${dt.day}");
        if (firstCheckinDate == null || dt.isBefore(firstCheckinDate)) {
          firstCheckinDate = dt;
        }
      }
      // Determine start date
      DateTime? startDate;
      if (createdAt != null) {
        startDate = createdAt.toDate();
      } else if (firstCheckinDate != null) {
        startDate = firstCheckinDate;
      }
      // If no createdAt and no check-ins, missed days = 0
      if (startDate == null) {
        setState(() {
          _currentStreak = 0;
          _longestStreak = 0;
          _missedDays = 0;
          _loading = false;
          _errorMessage = null;
        });
        return;
      }
      // If user is new today, don't count any missed days
      final todayDate = DateTime(now.year, now.month, now.day);
      final startDateOnly = DateTime(
        startDate.year,
        startDate.month,
        startDate.day,
      );
      if (startDateOnly.isAtSameMomentAs(todayDate)) {
        // Check if user has a check-in today
        String todayKey =
            "${todayDate.year}-${todayDate.month}-${todayDate.day}";
        bool checkedInToday = days.contains(todayKey);
        setState(() {
          _currentStreak = checkedInToday ? 1 : 0;
          _longestStreak = checkedInToday ? 1 : 0;
          _missedDays = 0;
          _loading = false;
          _errorMessage = null;
        });
        return;
      }
      // Calculate current streak, longest streak, and missed days
      int streak = 0;
      int longestStreak = 0;
      int missedDays = 0;
      DateTime day = DateTime(now.year, now.month, now.day);
      int tempStreak = 0;
      bool broken = false;
      // Go from today back to account creation date or first check-in
      while (!day.isBefore(
        DateTime(startDate.year, startDate.month, startDate.day),
      )) {
        String dayKey = "${day.year}-${day.month}-${day.day}";
        if (days.contains(dayKey)) {
          tempStreak++;
          if (!broken)
            streak =
                tempStreak; // current streak is only the first run of consecutive days from today
        } else {
          if (tempStreak > longestStreak) longestStreak = tempStreak;
          tempStreak = 0;
          missedDays++;
          if (!broken) {
            broken = true; // break current streak at first missed day
          }
        }
        day = day.subtract(const Duration(days: 1));
      }
      if (tempStreak > longestStreak) longestStreak = tempStreak;
      setState(() {
        _currentStreak = streak;
        _longestStreak = longestStreak;
        _missedDays = missedDays;
        _loading = false;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _errorMessage = 'Failed to load progress: ${e.toString()}';
      });
    }
  }

  Future<void> _fetchProgressData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _loading = false;
        _errorMessage = 'You must be signed in to view your progress.';
      });
      return;
    }
    try {
      // Fetch user profile to get habits
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final data = userDoc.data()!;
      final habits = List<Map<String, dynamic>>.from(data['habits'] ?? []);
      _habits = habits;

      // Separate habits by whether completed today
      final todayKey =
          "${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}";
      final completedTodayHabits = _habits
          .where((habit) => habit['completedToday'] == true)
          .toList();
      final uncompletedTodayHabits = _habits
          .where((habit) => habit['completedToday'] != true)
          .toList();

      // Store them in state so the UI can use them
      setState(() {
        _completedTodayHabits = completedTodayHabits;
        _uncompletedTodayHabits = uncompletedTodayHabits;
      });

      // Fetch daily check-ins for the past 30 days
      await _fetchDailyCheckins();

      // Use completedCount for weekly progress
      Map<String, int> completions = {};
      Map<String, int> targets = {};
      for (final habit in _habits) {
        final title = habit['title'] as String? ?? '';
        final completedCount = habit['completedCount'] ?? 0;
        completions[title] = completedCount;

        // Determine target completions for reference
        String freq = (habit['frequency'] as String? ?? '').toLowerCase();
        int target = 0;
        if (freq.contains('x/week')) {
          final n = int.tryParse(freq.split('x')[0].trim()) ?? 0;
          target = n;
        } else if (freq == 'daily') {
          target = 7;
        } else {
          target = 1;
        }
        targets[title] = target;
      }

      // Calculate weekly completion statistics
                      _calculateWeeklyProgress(completions, targets);

      setState(() {
        _habitCompletions = completions;
        _habitTarget = targets;
        _loading = false;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _errorMessage = 'Failed to load progress: ${e.toString()}';
      });
    }
  }

  // Add method to fetch daily check-ins
  Future<void> _fetchDailyCheckins() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final now = DateTime.now();
      final thirtyDaysAgo = now.subtract(const Duration(days: 29));

      // Generate calendar days
      _calendarDays.clear();
      _dailyHabitCompletions.clear();

      for (int i = 0; i < 30; i++) {
        final date = thirtyDaysAgo.add(Duration(days: i));
        final dateKey =
            "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
        _calendarDays[dateKey] = date;
        _dailyHabitCompletions[dateKey] = [];
      }

      // Fetch check-ins for the past 30 days
      final checkinsSnap = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('checkins')
          .where('timestamp', isGreaterThanOrEqualTo: thirtyDaysAgo)
          .get();

      // Process check-ins and map them to calendar days
      for (var doc in checkinsSnap.docs) {
        final timestamp = doc['timestamp'];
        final habitTitle = doc['habit'] as String?;
        final completed = doc['completed'] as bool?;

        if (timestamp == null || habitTitle == null || completed != true)
          continue;

        DateTime dt;
        if (timestamp is Timestamp) {
          dt = timestamp.toDate();
        } else if (timestamp is DateTime) {
          dt = timestamp;
        } else {
          continue;
        }

        final dateKey =
            "${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}";

        if (_dailyHabitCompletions.containsKey(dateKey)) {
          if (!_dailyHabitCompletions[dateKey]!.contains(habitTitle)) {
            _dailyHabitCompletions[dateKey]!.add(habitTitle);
          }
        }
      }
    } catch (e) {
      print('Error fetching daily check-ins: $e');
    }
  }

  // Add new method to calculate weekly progress
  void _calculateWeeklyProgress(
    Map<String, int> completions,
    Map<String, int> targets,
  ) {
    int totalCompleted = 0;
    int totalTarget = 0;

    for (final habit in _habits) {
      final title = habit['title'] as String? ?? '';
      final completed = completions[title] ?? 0;
      final target = targets[title] ?? 1;

      totalCompleted += completed;
      totalTarget += target;
    }

    _weeklyCompletedHabits = totalCompleted;
    _weeklyTotalHabits = totalTarget;
    _weeklyCompletionRate = totalTarget > 0
        ? (totalCompleted / totalTarget)
        : 0.0;
  }

  // Add method to manually refresh data
  Future<void> _refreshData() async {
    setState(() {
      _loading = true;
    });
    await _fetchStreak();
    await _fetchProgressData();
    await _fetchDailyCheckins(); // Add this line to refresh calendar data
  }

  void _onBackToHome(BuildContext context) {
    Nav.clearAndGo(context, Routes.home);
  }

  void _onNavTap(int index) {
    if (index == 2) return; // Already on Tracker
    switch (index) {
      case 0:
        Nav.replace(context, Routes.home);
        break;
      case 1:
        Nav.replace(context, Routes.companion);
        break;
      case 3:
        Nav.replace(context, Routes.friends);
        break;
      case 4:
        Nav.replace(context, Routes.settings);
        break;
      case 5:
        Nav.replace(context, Routes.chat);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BaseScreen(
      showAppBar: true,
      title: 'Progress',
      onBack: () => _onBackToHome(context),
      bottomNav: BottomNavBar(currentIndex: 2, onTap: _onNavTap),
      child: RefreshIndicator(
        onRefresh: _refreshData,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.withOpacity(0.3)),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              )
            : SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          'Your Progress',
                          style: theme.textTheme.displayLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Stat cards with frosted glass
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildFrostedStatCard(
                            theme,
                            Icons.local_fire_department,
                            'Current\nstreak',
                            _currentStreak > 0 ? '$_currentStreak' : '0',
                            true,
                          ),
                          _buildFrostedStatCard(
                            theme,
                            Icons.trending_up,
                            'Longest\nstreak',
                            '$_longestStreak',
                            false,
                          ),
                          _buildFrostedStatCard(
                            theme,
                            Icons.warning,
                            'Missed\ndays',
                            '$_missedDays',
                            false,
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      // Weekly progress card
                      WeeklyProgressCard(
                        weeklyCompletedHabits: _weeklyCompletedHabits,
                        weeklyTotalHabits: _weeklyTotalHabits,
                        weeklyCompletionRate: _weeklyCompletionRate,
                      ),
                      const SizedBox(height: 24),
                      // 30-Day Progress Calendar
                      CalendarProgressCard(
                        dailyHabitCompletions: _dailyHabitCompletions,
                        calendarDays: _calendarDays,
                        onDayTap: _showDayDetails,
                      ),
                      const SizedBox(height: 24),
                      HabitsComparisonSection(
                        uncompletedTodayHabits: _uncompletedTodayHabits,
                        habits: _habits,
                        habitCompletions: _habitCompletions,
                        habitTarget: _habitTarget,
                      ),
                      const SizedBox(height: 32),

                      // Motivational card
                      MotivationalCard(currentStreak: _currentStreak),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildFrostedStatCard(
    ThemeData theme,
    IconData icon,
    String label,
    String value,
    bool isHighlight,
  ) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isHighlight
              ? Colors.blue.withOpacity(0.25)
              : Colors.purple.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isHighlight
                ? Colors.blue.withOpacity(0.5)
                : Colors.purple.withOpacity(0.25),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isHighlight ? Colors.blue[700] : Colors.purple[700],
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: isHighlight ? Colors.blue[800] : Colors.purple[900],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Update the show day details method to remove debug info
  void _showDayDetails(DateTime date, List<String> completedHabits) {
    final theme = Theme.of(context);
    final dateString = "${date.month}/${date.day}/${date.year}";

    showDialog(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 450),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Habits for $dateString',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (completedHabits.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue.withOpacity(0.2)),
                        ),
                        child: Text(
                          'No habits completed on this day',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      )
                    else
                      ...completedHabits.map(
                        (habitTitle) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.green.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.green, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  habitTitle,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white70,
                          ),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
