import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:frontend/base.dart';
import 'package:frontend/shared_components/bottom_nav_bar.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/services/navigation_service.dart';
import 'package:frontend/routes/routes.dart';
import 'package:frontend/services/logger.dart';
import 'package:frontend/features/companion/services/treats_service.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:frontend/features/habits/domain/is_habit_overdue.dart';
import 'package:frontend/features/habits/data/habits_service.dart';
import 'package:frontend/features/habits/presentation/widgets/edit_habit_dialog.dart';
import 'package:frontend/features/habits/presentation/widgets/confirm_delete_dialog.dart';

class DailyTrackerScreen extends StatefulWidget {
  const DailyTrackerScreen({super.key});

  @override
  State<DailyTrackerScreen> createState() => _DailyTrackerScreenState();
}

class _DailyTrackerScreenState extends State<DailyTrackerScreen> {
  late List<Map<String, dynamic>> _habits;
  late List<bool> _completed;
  bool _dataLoaded = false;
  int _selectedIndex = 0;
  String? _errorMessage;
  bool _isLoading = true;
  Map<String, dynamic>? _userData;
  final TreatService treatService = TreatService();

  // NEW: per-habit streaks + today's progress
  Map<String, int> _habitStreaks = {};
  double _todayProgress = 0.0;

  // Overdue tracking
  Map<String, Set<String>> _completedDays = {};

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // ---------- NEW HELPERS (streaks + progress + date) ----------
  String _dayKey(DateTime d) =>
      "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";

  void _recalcTodayProgress() {
    if (_isLoading || !_dataLoaded || _habits.isEmpty) {
      _todayProgress = 0;
    } else {
      final done = _completed.where((c) => c).length;
      _todayProgress = (done / _habits.length).clamp(0.0, 1.0);
    }
  }

  Future<int> _computeStreakForHabit(String title) async {
    // "Ongoing" streak = consecutive days ending today with a completed check-in
    try {
      final checkinsRef = AuthService.userDoc.collection('checkins');
      final now = DateTime.now();
      final since = now.subtract(const Duration(days: 60)); // lookback window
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

      // must have completed today to have an "ongoing" streak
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
    final Map<String, int> result = {};
    for (final h in _habits) {
      final title = (h['title'] as String?)?.trim();
      if (title == null || title.isEmpty) continue;
      result[title] = await _computeStreakForHabit(title);
    }
    if (mounted) {
      setState(() {
        _habitStreaks = result;
      });
    }
  }

  /// Load completed days for all habits (for overdue calculation)
  Future<void> _loadCompletedDays() async {
    final Map<String, Set<String>> result = {};

    for (final habit in _habits) {
      final title = (habit['title'] as String?)?.trim();
      if (title == null || title.isEmpty) continue;

      try {
        // Wrap Firestore query in try-catch to handle missing index
        Set<String> completedDays = {};
        try {
          completedDays = await HabitsService.getCompletedDays(title);
        } catch (e) {
          Log.e(
            'Error getting completed days for habit: $title. Possibly missing Firestore index.',
            e,
          );
          completedDays = {}; // default to empty if query fails
        }

        result[title] = completedDays;
      } catch (e) {
        Log.e('Unexpected error loading completed days for habit: $title', e);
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
    return "${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}";
  }

  /// Get completed days for a habit (for overdue calculation)
  Set<String> _getCompletedDays(int index) {
    final habitTitle = _habits[index]['title'] as String? ?? '';
    return _completedDays[habitTitle] ?? {};
  }

  Widget _buildTodayProgress(ThemeData theme) {
    final pct = (_todayProgress * 100).round();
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
          Row(
            children: [
              Icon(
                Icons.trending_up,
                color: theme.colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Today’s Progress',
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
            value: _todayProgress,
            minHeight: 8,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(
              theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
  // -------------------------------------------------------------

  Future<void> _loadUserData() async {
    try {
      final user = AuthService.user;
      if (user == null) {
        setState(() {
          _errorMessage = 'User not authenticated. Please log in again.';
          _isLoading = false;
        });
        return;
      }

      Log.i('Current user: ${user.uid}');

      final docRef = AuthService.userDoc;
      final doc = await docRef.get();

      if (!doc.exists) {
        setState(() {
          _errorMessage = 'User data not found. Please complete onboarding.';
          _isLoading = false;
        });
        return;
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
          // Continue with local data even if update fails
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

      // NEW: compute today's progress
      _recalcTodayProgress();

      setState(() {
        _userData =
            {
                  ...data,
                  'habits': habits,
                  'lastCompletedDate': today.toIso8601String(),
                }
                as Map<String, dynamic>;
        _isLoading = false;
      });

      // NEW: compute per-habit streaks asynchronously
      await _populateAllHabitStreaks();

      // Load completed days for overdue calculation
      await _loadCompletedDays();
    } catch (e) {
      Log.e('Error loading user data', e);
      setState(() {
        _errorMessage =
            'Failed to load data. Please check your connection and try again.';
        _isLoading = false;
      });
    }
  }

  Future<void> _updateHabitStatus(int index, bool value) async {
    try {
      // Handle treats logic before setState
      if (value == true && _habits[index]['completedToday'] != true) {
        await treatService.createUserDocument();
        await treatService.incrementTreats(10);
        _habits[index]['completedCount'] =
            (_habits[index]['completedCount'] ?? 0) + 1;
      } else if (value == false && _habits[index]['completedToday'] == true) {
        if ((_habits[index]['completedCount'] ?? 0) > 0) {
          await treatService.createUserDocument();
          await treatService.incrementTreats(-10);
          _habits[index]['completedCount'] =
              (_habits[index]['completedCount'] ?? 1) - 1;
        }
      }

      setState(() {
        _completed[index] = value;
        _habits[index]['completedToday'] = value;
        _recalcTodayProgress(); // NEW: refresh top progress bar
      });

      final user = AuthService.user;
      if (user != null) {
        try {
          await AuthService.userDoc.update({
            'habits': _habits,
            'lastCompletedDate': DateTime.now().toIso8601String(),
          });

          // Try to add checkin record
          try {
            final checkinsRef = AuthService.userDoc.collection('checkins');
            await checkinsRef.add({
              'habit': _habits[index]['title'],
              'completed': value,
              'timestamp': DateTime.now(),
            });

            // NEW: recompute just this habit's streak
            final title = (_habits[index]['title'] as String?)?.trim();
            if (title != null && title.isNotEmpty) {
              final streak = await _computeStreakForHabit(title);
              if (mounted) {
                setState(() => _habitStreaks[title] = streak);
              }
            }
          } catch (e) {
            Log.e('Error adding checkin record', e);
            // Continue even if checkin fails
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
    switch (index) {
      case 0:
        Nav.replace(context, Routes.home);
        break;
      case 1:
        Nav.replace(context, Routes.companion);
        break;
      case 2:
        Nav.replace(context, Routes.tracker);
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

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: BaseScreen(
        showAppBar: false,
        bottomNav: BottomNavBar(currentIndex: 0, onTap: _onNavTap),
        child: _isLoading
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
                  _isLoading = true;
                  _dataLoaded = false;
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
    final name = _userData?['name'] ?? 'Friend';
    final List habits = _userData?['habits'] ?? [];

    if (!_dataLoaded) {
      return const Center(child: CircularProgressIndicator());
    }

    int remaining = _completed.where((c) => !c).length;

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
            _buildGreetingHeader(theme, name),
            const SizedBox(height: 16),

            // NEW: Top progress bar for today's completion %
            _buildTodayProgress(theme),

            const SizedBox(height: 16),
            Text(
              remaining == 0
                  ? "You're all done today! 🎉"
                  : "Only $remaining left today!",
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _habits.isEmpty
                  ? _buildEmptyState(theme)
                  : ListView(
                      physics: const BouncingScrollPhysics(),
                      children: [
                        // Today's Habits Section
                        if (incompleteHabitIndices.isNotEmpty) ...[
                          // NEW: show today's date (MM/DD) above active list
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withOpacity(
                                  0.08,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: theme.colorScheme.primary.withOpacity(
                                    0.2,
                                  ),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                _todayMmDd(),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          _buildSectionHeader(
                            theme,
                            "Today's Habits",
                            Icons.today,
                            theme.colorScheme.primary,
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'HI ${name.toUpperCase()} 👋',
          style: theme.textTheme.displayMedium,
        ),
        FutureBuilder<int?>(
          future: treatService.getTreats(),
          builder: (context, snapshot) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color.fromARGB(0, 0, 0, 0),
                      width: 2,
                    ),
                  ),
                  child: Text(
                    '🍪 ${snapshot.data ?? 0}',
                    style: const TextStyle(
                      fontSize: 17.5,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(229, 0, 0, 0),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        Image.asset(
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
      ],
    );
  }

  Widget _buildHabitCard(int index, ThemeData theme) {
    bool isSleepHabit = _habits[index]['title']
        .toString()
        .toLowerCase()
        .contains('sleep');
    bool isCompleted = _completed[index];
    final title = (_habits[index]['title'] as String?) ?? '';
    final streak = _habitStreaks[title.trim()] ?? 0;

    // Calculate overdue status
    final overdueResult = IsHabitOverdue.isHabitOverdue(
      _habits[index],
      completedDays: _getCompletedDays(index),
    );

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
                : overdueResult.overdue
                ? const Color(0xFFFFF3E0) // Light amber background for overdue
                : const Color(0xFFF0F4F2),
            borderRadius: BorderRadius.circular(16),
            border: isCompleted
                ? Border.all(color: Colors.green.withOpacity(0.3), width: 1)
                : overdueResult.overdue
                ? Border.all(
                    color: Colors.orange.withOpacity(0.5),
                    width: 2,
                  ) // Orange border for overdue
                : null,
            boxShadow: isCompleted
                ? [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : overdueResult.overdue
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

                  // NEW: 🔥 streak badge if ongoing
                  if (streak > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.orange.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '🔥 $streak',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Colors.orange,
                            ),
                          ),
                          // Show "at risk" pill if overdue and has streak
                          if (overdueResult.atRisk) ...[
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
                  ],

                  // Overdue warning icon
                  if (overdueResult.overdue) ...[
                    const SizedBox(width: 6),
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.orange,
                      size: 20,
                    ),
                  ],

                  if (isSleepHabit)
                    Icon(
                      Icons.nightlight_round,
                      color: isCompleted
                          ? Colors.green.shade700
                          : Colors.deepPurple,
                    ),
                ],
              ),
              if (_habits[index]['completedCount'] != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8.0, top: 2.0),
                  child: Text(
                    'Completed: ${_habits[index]['completedCount']}x',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isCompleted ? Colors.green.shade600 : null,
                    ),
                  ),
                ),

              // Overdue hint text
              if (overdueResult.overdue && !isCompleted)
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
                      Text(
                        'Complete now to keep your streak',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.orange.shade700,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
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
