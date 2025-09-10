import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:frontend/base.dart';
import 'package:frontend/features/habits/service/habits_service.dart';
import 'package:frontend/shared_components/bottom_nav_bar.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/services/logger.dart';
import 'package:frontend/features/companion/services/treats_service.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:frontend/features/habits/domain/is_habit_overdue.dart';
import 'package:frontend/features/habits/data/habits_service.dart';
import 'package:frontend/features/habits/presentation/widgets/edit_habit_dialog.dart';
import 'package:frontend/features/habits/presentation/widgets/confirm_delete_dialog.dart';
import 'package:frontend/controller/navigation_controller.dart';
import '../widgets/overdue_timer.dart';
import 'package:frontend/services/user_service.dart';

class DailyTrackerScreen extends StatefulWidget {
  const DailyTrackerScreen({super.key});

  @override
  State<DailyTrackerScreen> createState() => _DailyTrackerScreenState();
}

final UserService userService = UserService();

class _DailyTrackerScreenState extends State<DailyTrackerScreen> {
  // Computes streak up to a specific date (e.g., yesterday)
  Future<int> _computeStreakForHabitAtDate(String title, DateTime date) async {
    try {
      final checkinsRef = AuthService.userDoc.collection('checkins');
      final since = date.subtract(const Duration(days: 60));

      final snap = await checkinsRef
          .where('habit', isEqualTo: title)
          .where('completed', isEqualTo: true)
          .where('timestamp', isGreaterThanOrEqualTo: since)
          .orderBy('timestamp', descending: true)
          .get();

      final Set<String> days = {};
      for (final doc in snap.docs) {
        final ts = doc['timestamp'];
        DateTime dt;
        if (ts is Timestamp) {
          dt = ts.toDate();
        } else if (ts is DateTime) {
          dt = ts;
        } else {
          continue;
        }
        days.add(_dayKey(dt));
      }

      int streak = 0;
      DateTime cursor = DateTime(date.year, date.month, date.day);
      if (!days.contains(_dayKey(cursor))) return 0;
      while (days.contains(_dayKey(cursor))) {
        streak += 1;
        cursor = cursor.subtract(const Duration(days: 1));
      }
      return streak;
    } catch (e) {
      Log.e('Error computing streak for "$title" at date', e);
      return 0;
    }
  }

  late List<Map<String, dynamic>> _habits;
  late List<bool> _completed;
  int _selectedIndex = 0;
  String? _errorMessage;
  Map<String, dynamic>? _userData;
  final TreatService treatService = TreatService();
  final HabitService habitService = HabitService();
  // Store both current and previous streaks for each habit
  Map<String, Map<String, int>> _habitStreaks =
      {}; // {title: {'current': x, 'previous': y}}
  bool _streaksLoading = true;
  Map<String, Set<String>> _completedDays = {};
  int _generalCheckinStreak = 0;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _updateGeneralCheckinStreak();
  }

  Future<int> _computeGeneralDailyCheckinStreak() async {
    try {
      final checkinsRef = AuthService.userDoc.collection('checkins');
      final now = DateTime.now();
      final since = now.subtract(const Duration(days: 60));
      final snap = await checkinsRef
          .where('completed', isEqualTo: true)
          .where('timestamp', isGreaterThanOrEqualTo: since)
          .orderBy('timestamp', descending: true)
          .get();

      final Set<String> days = {};
      for (final doc in snap.docs) {
        final ts = doc['timestamp'];
        DateTime dt;
        if (ts is Timestamp) {
          dt = ts.toDate();
        } else if (ts is DateTime) {
          dt = ts;
        } else {
          continue;
        }
        days.add(_dayKey(dt));
      }

      int streak = 0;
      DateTime cursor = DateTime(now.year, now.month, now.day);
      if (!days.contains(_dayKey(cursor))) return 0;
      while (days.contains(_dayKey(cursor))) {
        streak += 1;
        cursor = cursor.subtract(const Duration(days: 1));
      }
      return streak;
    } catch (e) {
      Log.e('Error computing general daily checkin streak', e);
      return 0;
    }
  }

  Future<void> _updateGeneralCheckinStreak() async {
    final streak = await _computeGeneralDailyCheckinStreak();
    if (mounted) {
      setState(() {
        _generalCheckinStreak = streak;
      });
    }
  }

  String _dayKey(DateTime d) =>
      "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";

  void _recalcTodayProgress() {
    if (habitService.getIsLoading() ||
        !habitService.getDataLoaded() ||
        _habits.isEmpty) {
      habitService.setTodayProgressBar(0);
    } else {
      final done = _completed.where((c) => c).length;
      habitService.setTodayProgressBar((done / _habits.length).clamp(0.0, 1.0));
    }
  }

  Future<int> _computeStreakForHabit(String title) async {
    try {
      final checkinsRef = AuthService.userDoc.collection('checkins');
      final now = DateTime.now();
      final since = now.subtract(const Duration(days: 60));
      final snap = await checkinsRef
          .where('habit', isEqualTo: title)
          .where('completed', isEqualTo: true)
          .where('timestamp', isGreaterThanOrEqualTo: since)
          .orderBy('timestamp', descending: true)
          .get();

      final Set<String> days = {};
      for (final doc in snap.docs) {
        final ts = doc['timestamp'];
        DateTime dt;
        if (ts is Timestamp) {
          dt = ts.toDate();
        } else if (ts is DateTime) {
          dt = ts;
        } else {
          continue;
        }
        days.add(_dayKey(dt));
      }

      int streak = 0;
      DateTime cursor = DateTime(now.year, now.month, now.day);
      if (!days.contains(_dayKey(cursor))) return 0;
      while (days.contains(_dayKey(cursor))) {
        streak += 1;
        cursor = cursor.subtract(const Duration(days: 1));
      }
      return streak;
    } catch (e) {
      Log.e('Error computing streak for "$title"', e);
      return 0;
    }
  }

  Future<void> _populateAllHabitStreaks() async {
    final Map<String, Map<String, int>> result = {};
    for (final h in _habits) {
      final title = (h['title'] as String?)?.trim();
      if (title == null || title.isEmpty) continue;
      // Current streak (including today if completed)
      final currentStreak = await _computeStreakForHabit(title);
      // Previous streak (up to yesterday)
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final prevStreak = await _computeStreakForHabitAtDate(title, yesterday);
      result[title] = {'current': currentStreak, 'previous': prevStreak};
    }
    if (mounted) {
      setState(() {
        _habitStreaks = result;
      });
    }
    // Computes streak up to today
  }

  Future<void> _loadCompletedDays() async {
    final Map<String, Set<String>> result = {};

    for (final habit in _habits) {
      final title = (habit['title'] as String?)?.trim();
      if (title == null || title.isEmpty) continue;

      try {
        final completedDays = await HabitsService.getCompletedDays(title);
        result[title] = completedDays;
      } catch (e) {
        Log.e('Error loading completed days for habit: $title', e);
        result[title] = {};
      }
    }

    if (mounted) {
      setState(() {
        _completedDays = result;
      });
    }
  }

  String _todayMmDd() {
    final now = DateTime.now();

    const monthNames = [
      '', // placeholder for 0 index
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    const weekDays = [
      '', // placeholder for 0 index
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    final monthStr = monthNames[now.month];
    final dayStr = now.day.toString().padLeft(2, '0');
    final weekDayStr = weekDays[now.weekday];

    return "$weekDayStr, $monthStr $dayStr";
  }

  Set<String> _getCompletedDays(int index) {
    final habitTitle = _habits[index]['title'] as String? ?? '';
    return _completedDays[habitTitle] ?? {};
  }

  Widget _buildTodayProgress(ThemeData theme) {
    final progress = habitService.getTodayProgress();
    final pct = (progress * 100).round();
    int remaining = _completed.where((c) => !c).length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.06),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            theme, // ThemeData
            _todayMmDd(), // String title
            Icons.today, // IconData
            theme.colorScheme.primary, // Color
          ),
          SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.trending_up,
                color: theme.colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Current Progress',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: theme.colorScheme.primary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,

                  // Computes streak up to a specific date (e.g., yesterday)
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$pct%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(
              theme.colorScheme.primary,
            ),
          ),
          SizedBox(height: 20),
          Center(
            child: Text(
              remaining == 0
                  ? "You're all done today! 🎉"
                  : "Only $remaining left today!",
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _loadUserData() async {
    setState(() {
      habitService.setIsLoading(true);
      habitService.setErrorMessage(null);
      _streaksLoading = true;
    });

    try {
      await habitService.loadUserData();

      if (mounted) {
        setState(() {
          _habits = habitService.getHabits();
          _completed = habitService.getCompleted();
          _errorMessage = habitService.getErrorMessage();
          _recalcTodayProgress();
        });
        // Wait for all streaks to be populated before rendering
        await _populateAllHabitStreaks();
        if (mounted) {
          setState(() {
            habitService.setIsLoading(false);
            _streaksLoading = false;
          });
        }
      }
    } catch (e) {
      Log.e('Error in screen _loadUserData', e);
      if (mounted) {
        setState(() {
          habitService.setErrorMessage(
            'Failed to load data. Please check your connection.',
          );
          habitService.setIsLoading(false);
          _streaksLoading = false;
        });
      }
    }
  }

  Future<void> _updateHabitStatus(int index, bool value) async {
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

      setState(() {
        _completed[index] = value;
        _habits[index]['completedToday'] = value;
        _recalcTodayProgress();
      });

      final user = AuthService.user;
      if (user != null) {
        try {
          await AuthService.userDoc.update({
            'habits': _habits,
            'lastCompletedDate': DateTime.now().toIso8601String(),
          });

          // Only allow one checkin per habit per day
          final checkinsRef = AuthService.userDoc.collection('checkins');
          final todayKey = _dayKey(DateTime.now());
          final title = (_habits[index]['title'] as String?)?.trim();
          if (title != null && title.isNotEmpty) {
            // Remove any existing checkin for this habit today
            final existing = await checkinsRef
                .where('habit', isEqualTo: title)
                .where('completed', isEqualTo: true)
                .get();
            for (final doc in existing.docs) {
              final ts = doc['timestamp'];
              DateTime dt;
              if (ts is Timestamp) {
                dt = ts.toDate();
              } else if (ts is DateTime) {
                dt = ts;
              } else {
                continue;
              }
              if (_dayKey(dt) == todayKey) {
                await doc.reference.delete();
              }
            }
            // Add checkin only if marking as completed
            if (value == true) {
              await checkinsRef.add({
                'habit': title,
                'completed': true,
                'timestamp': DateTime.now(),
              });
            }
            // Recompute streaks (current and previous)
            final currentStreak = await _computeStreakForHabit(title);
            final yesterday = DateTime.now().subtract(const Duration(days: 1));
            final prevStreak = await _computeStreakForHabitAtDate(
              title,
              yesterday,
            );
            if (mounted) {
              setState(
                () => _habitStreaks[title] = {
                  'current': currentStreak,
                  'previous': prevStreak,
                },
              );
            }
            // Update general streak
            await _updateGeneralCheckinStreak();
          }
        } catch (e) {
          Log.e('Error updating Firestore', e);
          // Show a snackbar to inform user but don't block the UI
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Habit updated locally. Sync will retry later.'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        }
      }
    } catch (e) {
      Log.e('Error updating habit status', e);
      // Revert the change if there was an error
      setState(() {
        _completed[index] = !value;
        _habits[index]['completedToday'] = !value;
        _recalcTodayProgress();
      });
    }
  }

  void _onNavTap(int index) {
    if (index == _selectedIndex) return;

    setState(() {
      _selectedIndex = index;
    });

    NavigationController.goToTab(context, index);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: BaseScreen(
        showAppBar: false,
        bottomNav: BottomNavBar(currentIndex: 0, onTap: _onNavTap),
        child: habitService.getIsLoading() || _streaksLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
            ? _buildErrorState(theme, _errorMessage!)
            : _buildHomeContent(theme),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewHabit,
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildErrorState(ThemeData theme, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(
              message,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _errorMessage = null;
                  habitService.setIsLoading(true);
                  habitService.setIsDataLoaded(false);
                });
                _loadUserData();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent(ThemeData theme) {
    final name = UserService.getName();

    if (!habitService.getDataLoaded()) {
      return const Center(child: CircularProgressIndicator());
    }
    // Separate habits into completed and incomplete
    List<int> incompleteHabitIndices = [];
    List<int> completedHabitIndices = [];

    for (int i = 0; i < _habits.length; i++) {
      if (_completed[i]) {
        completedHabitIndices.add(i);
      } else {
        incompleteHabitIndices.add(i);
      }
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          children: [
            FutureBuilder<String>(
              future: UserService.getName(), // your future
              builder: (context, asyncSnapshot) {
                if (asyncSnapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                }

                if (asyncSnapshot.hasError) {
                  return Text("Error: ${asyncSnapshot.error}");
                }

                final name = asyncSnapshot.data ?? '';
                return _buildGreetingHeader(theme, name);
              },
            ),

            const SizedBox(height: 16),

            // NEW: Top progress bar for today's completion %
            _buildTodayProgress(theme),

            const SizedBox(height: 16),
            Expanded(
              child: _habits.isEmpty
                  ? _buildEmptyState(theme)
                  : ListView(
                      physics: const BouncingScrollPhysics(),
                      children: [
                        if (incompleteHabitIndices.isNotEmpty) ...[
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                            ),
                          ),
                          SizedBox(height: 10),
                          _buildSectionHeader(
                            theme, // ThemeData
                            'Today\'s Habits', // String title
                            Icons.timer, // IconData
                            theme.colorScheme.primary, // Color
                          ),
                          const SizedBox(height: 12),
                          ...incompleteHabitIndices.map(
                            (index) => AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              transitionBuilder:
                                  (Widget child, Animation<double> animation) {
                                    return SlideTransition(
                                      position:
                                          Tween<Offset>(
                                            begin: const Offset(0, -0.5),
                                            end: Offset.zero,
                                          ).animate(
                                            CurvedAnimation(
                                              parent: animation,
                                              curve: Curves.easeInOut,
                                            ),
                                          ),
                                      child: FadeTransition(
                                        opacity: animation,
                                        child: child,
                                      ),
                                    );
                                  },
                              child: _buildHabitCard(index, theme),
                              key: ValueKey('incomplete_$index'),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],

                        // Divider between sections
                        if (incompleteHabitIndices.isNotEmpty &&
                            completedHabitIndices.isNotEmpty)
                          _buildSectionDivider(theme),

                        // Finished Habits Section
                        if (completedHabitIndices.isNotEmpty) ...[
                          _buildSectionHeader(
                            theme,
                            "Finished Habits",
                            Icons.check_circle,
                            Colors.green,
                          ),
                          const SizedBox(height: 12),
                          ...completedHabitIndices.map(
                            (index) => AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              transitionBuilder:
                                  (Widget child, Animation<double> animation) {
                                    return SlideTransition(
                                      position:
                                          Tween<Offset>(
                                            begin: const Offset(0, 0.5),
                                            end: Offset.zero,
                                          ).animate(
                                            CurvedAnimation(
                                              parent: animation,
                                              curve: Curves.easeInOut,
                                            ),
                                          ),
                                      child: FadeTransition(
                                        opacity: animation,
                                        child: child,
                                      ),
                                    );
                                  },
                              child: _buildHabitCard(index, theme),
                              key: ValueKey('completed_$index'),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],

                        const SizedBox(height: 80),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 64,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            'No habits set yet!',
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Complete onboarding to set up your habits.',
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildGreetingHeader(ThemeData theme, String name) {
    return SizedBox(
      height: 70, // enough to hold frog image
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Left side (avatar + name)
          Align(
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.grey[200],
                    child: const Icon(
                      Icons.person,
                      size: 36,
                      color: Colors.black54,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text("$name", style: theme.textTheme.displayMedium),
              ],
            ),
          ),

          // Center (treats + general streak, matched UI)
          Align(
            alignment: Alignment.center,
            child: FutureBuilder<int?>(
              future: treatService.getTreats(),
              builder: (context, snapshot) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.brown.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.brown.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Text('🍪', style: TextStyle(fontSize: 18)),
                          const SizedBox(width: 4),
                          Text(
                            'Treats: ${snapshot.data ?? 0}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.brown.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.brown.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            color: Theme.of(context).colorScheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Daily Check-in: $_generalCheckinStreak',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          // Right side (frog)
          Align(
            alignment: Alignment.centerRight,
            child: Image.asset(
              'assets/frog.png',
              height: 60,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.sentiment_very_satisfied,
                  size: 60,
                  color: Colors.grey,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHabitCard(int index, ThemeData theme) {
    bool isSleepHabit = _habits[index]['title']
        .toString()
        .toLowerCase()
        .contains('sleep');
    bool isCompleted = _completed[index];
    bool isRedeemed = _habits[index]['redeemed'] ?? false;
    bool isOptional = _habits[index]['optional'] ?? false;
    final title = (_habits[index]['title'] as String?) ?? '';
    final streakMap =
        _habitStreaks[title.trim()] ?? {'current': 0, 'previous': 0};
    final streak = isCompleted
        ? streakMap['current'] ?? 0
        : streakMap['previous'] ?? 0;
    // Calculate overdue status
    final overdueResult = IsHabitOverdue.isHabitOverdue(
      _habits[index],
      completedDays: _getCompletedDays(index),
    );

    // Calculate treat bonus for streak milestones
    int baseTreats = 10;
    int bonusTreats = 0;
    if (streak >= 15) {
      bonusTreats = 15;
    } else if (streak >= 10) {
      bonusTreats = 10;
    } else if (streak >= 5) {
      bonusTreats = 5;
    }
    int totalTreats = baseTreats + bonusTreats;

    return Slidable(
      key: ValueKey(index),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => _editHabit(index),
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: 'Edit',
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              bottomLeft: Radius.circular(16),
            ),
          ),
          SlidableAction(
            onPressed: (_) => _addNoteToHabit(index),
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
            icon: Icons.note_add,
            label: 'Note',
          ),
          SlidableAction(
            onPressed: (_) => _deleteHabit(index),
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Delete',
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: () => _showHabitDetails(context, _habits[index]),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
          decoration: BoxDecoration(
            color: isCompleted
                ? const Color(0xFFE8F5E8).withOpacity(0.7)
                : overdueResult.overdue && !isOptional
                ? const Color(0xFFFFF3E0)
                : isOptional
                ? const Color(0xFFD0E8FF)
                : const Color(0xFFF0F4F2),
            borderRadius: BorderRadius.circular(16),
            border: isCompleted
                ? Border.all(color: Colors.green.withOpacity(0.3), width: 1)
                : overdueResult.overdue && !isOptional
                ? Border.all(color: Colors.orange.withOpacity(0.5), width: 2)
                : isOptional
                ? Border.all(
                    color: Colors.blue.withOpacity(0.5),
                    width: 2,
                  ) // optional color
                : null,

            boxShadow: isCompleted
                ? [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : overdueResult.overdue && !isOptional
                ? [
                    BoxShadow(
                      color: Colors.orange.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Checkbox(
                    value: isCompleted,
                    onChanged: (val) {
                      if (val != null) {
                        _updateHabitStatus(index, val);
                      }
                    },
                    activeColor: Colors.green,
                  ),
                  Icon(
                    _getHabitIcon(_habits[index]['category']),
                    color: isCompleted ? Colors.green.shade700 : Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isCompleted
                            ? Colors.green.shade700
                            : (isSleepHabit ? Colors.deepPurple : Colors.black),
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                  // Always show streak badge
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 18.0),
                          child: Text(
                            '🔥 $streak',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Colors.orange,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        // Show "at risk" pill if overdue and has streak
                        if (overdueResult.atRisk && streak > 0) ...[
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.8),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'at risk',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: 10),
                  if (isSleepHabit)
                    Icon(
                      Icons.nightlight_round,
                      color: isCompleted
                          ? Colors.green.shade700
                          : Colors.deepPurple,
                    ),
                ],
              ),
              if (isCompleted && !isRedeemed && !isOptional)
                Padding(
                  padding: const EdgeInsets.only(left: 5.0),
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: ElevatedButton(
                      onPressed: () async {
                        await habitService.updateHabitRedeemed(index, true);
                        await treatService.incrementTreats(totalTreats);
                        setState(() {
                          _habits[index]['redeemed'] = true;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              bonusTreats > 0
                                  ? 'Bonus! $baseTreats +$bonusTreats for $streak-day streak!'
                                  : 'Claimed $baseTreats treats!',
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Text('Claim: $totalTreats 🍪'),
                    ),
                  ),
                ),
              SizedBox(height: 10),
              if (_habits[index]['completedCount'] != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8.0, top: 2.0),
                  child: Text(
                    'Days Completed: ${_habits[index]['completedCount']}x',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isCompleted ? Colors.green.shade600 : null,
                    ),
                  ),
                ),

              // Overdue hint text
              if (overdueResult.overdue && !isCompleted && !isOptional)
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0, top: 4.0),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 14,
                            color: Colors.orange.shade700,
                          ),
                          const SizedBox(width: 4),
                          (streak > 0)
                              ? Text(
                                  'Habit Type: Must-Do. Complete now to keep your streak!',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: Colors.orange.shade700,
                                    fontStyle: FontStyle.italic,
                                    fontSize: 14,
                                  ),
                                )
                              : Text(
                                  'Habit Type: Must-Do',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: Colors.orange.shade700,
                                    fontStyle: FontStyle.italic,
                                    fontSize: 14,
                                  ),
                                ),
                        ],
                      ),
                    ),
                  ],
                ),
              if (!isCompleted && isOptional)
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0, top: 4.0),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 14,
                            color: const Color.fromARGB(255, 0, 123, 245),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Habit Type: Optional. Take your time, relax.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: const Color.fromARGB(255, 0, 110, 245),
                              fontStyle: FontStyle.italic,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

              if (overdueResult.overdue &&
                  !isCompleted &&
                  !isOptional &&
                  streak > 0)
                Padding(
                  padding: const EdgeInsets.only(left: 7.0, top: 4.0),
                  child: OverdueTimer(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Show full detail modal
  void _showHabitDetails(BuildContext context, Map<String, dynamic> habit) {
    final title = (habit['title'] as String?)?.trim() ?? '';
    final liveStreak = _habitStreaks[title] ?? (habit['streak'] ?? 0);

    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit['title'] ?? '',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (habit['notes'] != null &&
                      habit['notes'].toString().isNotEmpty)
                    Text("📝 Notes: ${habit['notes']}"),
                  const SizedBox(height: 8),
                  Text("🔥 Streak: $liveStreak days"),
                  Text("📅 Created: ${habit['createdAt'] ?? 'Unknown'}"),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close),
                      label: const Text("Close"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Icon helper
  IconData _getHabitIcon(String? category) {
    switch (category?.toLowerCase()) {
      case 'exercise':
        return Icons.fitness_center;
      case 'reading':
        return Icons.menu_book;
      case 'sleep':
        return Icons.nightlight_round;
      case 'diet':
        return Icons.local_dining;
      default:
        return Icons.check_circle_outline;
    }
  }

  /// Edit habit with enhanced dialog
  void _editHabit(int index) {
    showDialog(
      context: context,
      builder: (ctx) => EditHabitDialog(
        habit: _habits[index],
        onSave: (updatedHabit) async {
          try {
            // Update local state
            setState(() {
              _habits[index] = updatedHabit;
            });

            // Update Firestore
            final habitId = updatedHabit['id'] as String?;
            if (habitId != null) {
              await HabitsService.updateHabit(habitId, updatedHabit);
            } else {
              // Fallback: update the entire habits array
              await AuthService.userDoc.update({'habits': _habits});
            }

            // Refresh streak cache for renamed habit
            _populateAllHabitStreaks();

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Habit updated successfully')),
            );
          } catch (e) {
            Log.e('Error updating habit', e);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error updating habit: ${e.toString()}')),
            );
          }
        },
      ),
    );
  }

  /// Add a note to a habit
  void _addNoteToHabit(int index) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Add Note"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: "Note"),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _habits[index]['notes'] = controller.text;
              });
              Navigator.pop(ctx);
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  /// Delete habit with confirmation dialog
  void _deleteHabit(int index) {
    final habitName = _habits[index]['title'] as String? ?? 'this habit';

    showDialog(
      context: context,
      builder: (ctx) => ConfirmDeleteDialog(
        habitName: habitName,
        onConfirm: () async {
          try {
            // Remove from local state
            setState(() {
              final removed = (_habits[index]['title'] as String?)?.trim();
              _habits.removeAt(index);
              _completed.removeAt(index);
              if (removed != null) {
                _habitStreaks.remove(removed);
                _completedDays.remove(removed);
              }
              _recalcTodayProgress();
            });

            // Delete from Firestore
            final habitId = _habits[index]['id'] as String?;
            if (habitId != null) {
              await HabitsService.deleteHabit(habitId);
            } else {
              // Fallback: update the entire habits array
              await AuthService.userDoc.update({'habits': _habits});
            }

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Habit deleted successfully')),
            );
          } catch (e) {
            Log.e('Error deleting habit', e);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error deleting habit: ${e.toString()}')),
            );
          }
        },
      ),
    );
  }

  /// Add a new habit
  void _addNewHabit() {
    final newHabit = {
      'title': '',
      'frequency': 'daily',
      'category': 'general',
      'completedToday': false,
      'optional': false,
      'completedCount': 0,
      'createdAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    };

    showDialog(
      context: context,
      builder: (ctx) => EditHabitDialog(
        habit: newHabit,
        onSave: (habitData) async {
          try {
            // Add to local state
            setState(() {
              _habits.add(habitData);
              _completed.add(false);
            });

            // Save to Firestore
            await AuthService.userDoc.update({'habits': _habits});

            // Refresh data
            _recalcTodayProgress();
            await _populateAllHabitStreaks();
            await _loadCompletedDays();

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Habit added successfully')),
            );
          } catch (e) {
            Log.e('Error adding habit', e);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error adding habit: ${e.toString()}')),
            );
          }
        },
      ),
    );
  }

  Widget _buildSectionHeader(
    ThemeData theme,
    String title,
    IconData icon,
    Color color,
  ) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 8),
          Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionDivider(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    theme.colorScheme.onSurface.withOpacity(0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 4.0,
            ),
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.arrow_downward,
              size: 16,
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    theme.colorScheme.onSurface.withOpacity(0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
