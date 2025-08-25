import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:frontend/base.dart';
import 'package:frontend/shared_components/bottom_nav_bar.dart';
import 'package:frontend/features/companion/services/treats_service.dart';
import 'package:frontend/shared_components/habit_card.dart';
import 'package:frontend/features/habits/services/user_service.dart';
import 'package:frontend/controller/navigation_controller.dart';
import 'package:frontend/shared_components/section_header.dart';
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
  int _selectedIndex = 0;
  final TreatService _treatService = TreatService();
  final UserService _userService = UserService();
  Map<String, dynamic>? _userData;
  String? _errorMessage;
  bool _isLoading = true;

  // NEW: per-habit streaks + today's progress
  Map<String, int> _habitStreaks = {};
  double _todayProgress = 0.0;

  // Overdue tracking
  Map<String, Set<String>> _completedDays = {};

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  // ---------- NEW HELPERS (streaks + progress + date) ----------
  String _dayKey(DateTime d) =>
      "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";

  void _recalcTodayProgress() {
    if (_isLoading || !_userService.isDataLoaded() || _userService.getHabits().isEmpty) {
      _todayProgress = 0;
    } else {
      final done = _userService.getCompleted().where((c) => c).length;
      _todayProgress = (done / _userService.getHabits().length).clamp(0.0, 1.0);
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
    for (final h in _userService.getHabits()) {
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

    for (final habit in _userService.getHabits()) {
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
    return "${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}";
  }

  /// Get completed days for a habit (for overdue calculation)
  Set<String> _getCompletedDays(int index) {
    final habitTitle = _userService.getHabits()[index]['title'] as String? ?? '';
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

  Future<void> _fetchUserData() async {
    setState(() => _isLoading = true);
    try {
      await _userService.loadUserData();
      setState(() {
        _userData = _userService.getUserData();
        _errorMessage = null;
      });
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BaseScreen(
      showAppBar: false,
      bottomNav: BottomNavBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          if (index == _selectedIndex) return;
          setState(() => _selectedIndex = index);
          NavigationController.goToTab(context, index);
        },
      ),
      child: _userService.isLoading()
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? _buildErrorState(theme, _errorMessage!)
          : _buildHomeContent(theme),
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
                  _userService.setIsLoading(true);
                  _userService.setDataLoaded(false);
                });
                _fetchUserData();
              },
              child: Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent(ThemeData theme) {
    if (!_userService.isDataLoaded()) {
      return const Center(child: CircularProgressIndicator());
    }

    final _completed = _userService.getCompleted();
    int remaining = _completed.where((c) => !c).length;

    // Separate habits into completed and incomplete
    List<int> incompleteHabitIndices = [];
    List<int> completedHabitIndices = [];
    _userService.organizeHabits(completedHabitIndices, incompleteHabitIndices);

    final habits = _userService.getHabits();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          children: [
            _buildGreetingHeader(theme, _userService.getUserName()),
            const SizedBox(height: 16),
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
              child: _userService.isHabitsEmpty()
                  ? _buildEmptyState(theme)
                  : ListView(
                physics: const BouncingScrollPhysics(),
                children: [
                  // 🔹 Incomplete Habits Section
                  if (incompleteHabitIndices.isNotEmpty) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: theme.colorScheme.primary.withOpacity(0.2),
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
                  SectionHeader(
                    title: "Today's Habits",
                    icon: Icons.today,
                    color: theme.colorScheme.primary,
                  ),

                    const SizedBox(height: 12),

                    ...incompleteHabitIndices.map((index) {
                      final habit = habits[index];
                      final title = (habit['title'] as String?) ?? '';
                      final streak = _habitStreaks[title.trim()] ?? 0;
                      final overdueResult = IsHabitOverdue.isHabitOverdue(
                        habit,
                        completedDays: _getCompletedDays(index),
                      );

                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, animation) {
                          return SlideTransition(
                            position: Tween<Offset>(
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
                        key: ValueKey('incomplete_$index'),
                        child: HabitCard(
                          habit: habit,
                          isCompleted: _completed[index],
                          isOverdue: overdueResult.overdue,
                          isAtRisk: overdueResult.atRisk,
                          streak: streak,
                          onDelete: () => _deleteHabit(index),
                          onEdit: () => _editHabit(index),
                          onAddNote: () => _addNoteToHabit(index),
                          onToggleCompleted: (val) async {
                            await _userService.updateHabitStatus(index, val);
                            setState(() {});
                          },
                          onTap: () => _showHabitDetails(context, habit),
                        ),
                      );
                    }),
                    const SizedBox(height: 20),
                  ],

                  // 🔹 Divider between sections
                  if (incompleteHabitIndices.isNotEmpty &&
                      completedHabitIndices.isNotEmpty)
                    _buildSectionDivider(theme),

                  // 🔹 Completed Habits Section
                  if (completedHabitIndices.isNotEmpty) ...[
    SectionHeader(
    title: "Finished Habits",
    icon: Icons.check_circle,
    color: Colors.green,
    ),

                    const SizedBox(height: 12),

                    ...completedHabitIndices.map((index) {
                      final habit = habits[index];
                      final title = (habit['title'] as String?) ?? '';
                      final streak = _habitStreaks[title.trim()] ?? 0;
                      final overdueResult = IsHabitOverdue.isHabitOverdue(
                        habit,
                        completedDays: _getCompletedDays(index),
                      );

                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, animation) {
                          return SlideTransition(
                            position: Tween<Offset>(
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
                        key: ValueKey('completed_$index'),
                        child: HabitCard(
                          habit: habit,
                          isCompleted: _completed[index],
                          isOverdue: overdueResult.overdue,
                          isAtRisk: overdueResult.atRisk,
                          streak: streak,
                          onDelete: () => _deleteHabit(index),
                          onEdit: () => _editHabit(index),
                          onAddNote: () => _addNoteToHabit(index),
                          onToggleCompleted: (val) async {
                            await _userService.updateHabitStatus(index, val);
                            setState(() {});
                          },
                          onTap: () => _showHabitDetails(context, habit),
                        ),
                      );
                    }),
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
          future: _treatService.getTreats(),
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
                    style: TextStyle(
                      fontSize: 17.5,
                      fontWeight: FontWeight.bold,
                      color: const Color.fromARGB(229, 0, 0, 0),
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
    final _habits = _userService.getHabits();
    final controller = TextEditingController(text: _habits[index]['title']);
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
    final _habits = _userService.getHabits();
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
    final habitName = _userService.getHabits()[index]['title'] as String? ?? 'this habit';

    showDialog(
      context: context,
      builder: (ctx) => ConfirmDeleteDialog(
        habitName: habitName,
        onConfirm: () async {
          try {
            // Remove from local state
            setState(() {
              final removed = (_userService.getHabits()[index]['title'] as String?)?.trim();
              _userService.getHabits().removeAt(index);
              _userService.getCompleted().removeAt(index);
              if (removed != null) {
                _habitStreaks.remove(removed);
                _completedDays.remove(removed);
              }
              _recalcTodayProgress();
            });

            // Delete from Firestore
            final habitId = _userService.getHabits()[index]['id'] as String?;
            if (habitId != null) {
              await HabitsService.deleteHabit(habitId);
            } else {
              // Fallback: update the entire habits array
              await AuthService.userDoc.update({'habits': _userService.getHabits()});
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
    final _habits = _userService.getHabits();
    final _completed = _userService.getCompleted();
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
            setState(() {
              _habits.add(habitData);
              _completed.add(false);
            });

            await AuthService.userDoc.update({'habits': _habits});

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
