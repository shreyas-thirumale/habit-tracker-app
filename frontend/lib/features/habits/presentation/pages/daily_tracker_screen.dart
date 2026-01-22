import 'package:flutter/material.dart';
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
import 'package:frontend/services/profile_picture_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:frontend/features/habits/presentation/widgets/section_divider.dart';
import 'package:frontend/services/achievements_service.dart';
import 'package:frontend/shared_components/section_header.dart';
import 'package:frontend/shared_components/mini_calendar_grid.dart';
import 'dart:ui';

class DailyTrackerScreen extends StatefulWidget {
  const DailyTrackerScreen({super.key});

  @override
  State<DailyTrackerScreen> createState() => _DailyTrackerScreenState();
}

final UserService userService = UserService();

class _DailyTrackerScreenState extends State<DailyTrackerScreen> {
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
  int _treats = 0;
  String _userName = '';
  Map<String, Achievement> _achievements = {};
  String?
  _profilePictureAsset; // local asset file name (from ProfilePictureService)
  String? _profilePhotoUrl; // fallback network photo URL from FirebaseAuth

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _updateGeneralCheckinStreak();
    _loadTreats();
    _loadUserName();
    _loadProfilePicture();
  }

  Future<void> _loadProfilePicture() async {
    try {
      // Prefer selected profile picture asset saved in Firestore
      final selected = await ProfilePictureService.getSelectedProfilePicture();
      final photoUrl = FirebaseAuth.instance.currentUser?.photoURL;

      if (mounted) {
        setState(() {
          _profilePictureAsset = selected; // may be null
          _profilePhotoUrl = photoUrl; // may be null
        });
      }
    } catch (e) {
      // ignore errors; keep defaults
    }
  }

  Future<void> _updateGeneralCheckinStreak() async {
    final streak = await UserService.getLoginStreak();
    if (mounted) {
      setState(() {
        _generalCheckinStreak = streak;
      });
    }
  }

  Future<void> _loadTreats() async {
    try {
      final treats = await treatService.getTreats();
      UserService.checkAndUpdateLoginStreak();
      if (mounted) {
        setState(() {
          _treats = treats ?? 0;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _treats = 0;
        });
      }
    }
  }

  Future<void> _loadAchievements() async {
    try {
      final ach = await AchievementsService.loadAchievements();
      if (mounted) {
        setState(() {
          _achievements = ach;
        });
      }
    } catch (e) {
      // ignore, non-blocking
    }
  }

  Future<void> _loadUserName() async {
    try {
      final name = await UserService.getName();
      if (mounted) {
        setState(() {
          _userName = name ?? '';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _userName = '';
        });
      }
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
        color: theme.colorScheme.primary.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.primary.withOpacity(0.25),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: _todayMmDd(),
            icon: Icons.today,
            color: theme.colorScheme.primary,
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
      await _loadAchievements();

      if (mounted) {
        setState(() {
          _habits = habitService.getHabits();
          _completed = habitService.getCompleted();
          _errorMessage = habitService.getErrorMessage();
          _recalcTodayProgress();
          _evaluateAndUnlockAchievements();
        });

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

  void _evaluateAndUnlockAchievements() async {
    // any habit completed today?
    final anyCompletedToday = _completed.any((c) => c);
    // determine max current streak from habits
    int maxStreak = 0;
    for (final h in _habits) {
      final s = h['streak'];
      if (s is int) {
        if (s > maxStreak) maxStreak = s;
      } else if (s is String) {
        final v = int.tryParse(s) ?? 0;
        if (v > maxStreak) maxStreak = v;
      } else if (s == null) {
        // Handle null streak values
        continue;
      }
    }
    await AchievementsService.evaluate(
      anyHabitCompletedToday: anyCompletedToday,
      maxCurrentStreak: maxStreak,
    );
    // refresh local achievements cache after potential unlocks
    await _loadAchievements();
  }

  Future<void> _updateHabitStatus(int index, bool value) async {
    try {
      // Ensure completedCount is always an int
      int completedCount = 0;
      var cc = _habits[index]['completedCount'];
      if (cc is int) {
        completedCount = cc;
      } else if (cc is String) {
        completedCount = int.tryParse(cc) ?? 0;
      } else {
        completedCount = 0;
      }
      if (value == true && _habits[index]['completedToday'] != true) {
        completedCount = completedCount + 1;
        _habits[index]['completedCount'] = completedCount;
      } else if (value == false && _habits[index]['completedToday'] == true) {
        if (completedCount > 0) {
          completedCount = completedCount - 1;
          _habits[index]['completedCount'] = completedCount;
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
          // Re-evaluate achievements on each completion toggle
          _evaluateAndUnlockAchievements();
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
            _buildGreetingHeader(theme, _userName),
            const SizedBox(height: 16),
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
                          SectionHeader(
                            title: 'Today\'s Habits',
                            icon: Icons.timer,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 12),
                          // Responsive grid layout for incomplete habits
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final screenWidth = constraints.maxWidth;
                              final isSmallScreen = screenWidth < 600;

                              return Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: incompleteHabitIndices.map((index) {
                                  return SizedBox(
                                    width: isSmallScreen
                                        ? double.infinity
                                        : (screenWidth - 12) / 2,
                                    child: AnimatedSwitcher(
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      transitionBuilder:
                                          (
                                            Widget child,
                                            Animation<double> animation,
                                          ) {
                                            return SlideTransition(
                                              position:
                                                  Tween<Offset>(
                                                    begin: const Offset(
                                                      0,
                                                      -0.5,
                                                    ),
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
                                  );
                                }).toList(),
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                        ],
                        Align(
                          alignment: Alignment.center, // center the button
                          child: SizedBox(
                            width: 65,
                            height: 35,
                            child: ElevatedButton(
                              onPressed: _addNewHabit,
                              style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Icon(Icons.add, size: 18),
                            ),
                          ),
                        ),

                        // Divider between sections
                        if (incompleteHabitIndices.isNotEmpty &&
                            completedHabitIndices.isNotEmpty)
                          const SectionDivider(),
                        // Finished Habits Section
                        if (completedHabitIndices.isNotEmpty) ...[
                          SectionHeader(
                            title: "Finished Habits",
                            icon: Icons.check_circle,
                            color: Colors.green,
                          ),
                          const SizedBox(height: 12),
                          // Responsive grid layout for completed habits
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final screenWidth = constraints.maxWidth;
                              final isSmallScreen = screenWidth < 600;

                              return Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: completedHabitIndices.map((index) {
                                  return SizedBox(
                                    width: isSmallScreen
                                        ? double.infinity
                                        : (screenWidth - 12) / 2,
                                    child: AnimatedSwitcher(
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      transitionBuilder:
                                          (
                                            Widget child,
                                            Animation<double> animation,
                                          ) {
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
                                  );
                                }).toList(),
                              );
                            },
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
    final progressPct = habitService.getTodayProgress() * 100;
    String frogMood = '';

    if (progressPct >= 75) {
      frogMood = 'assets/frog_happy.png';
    } else if (progressPct >= 50) {
      frogMood = 'assets/frog_upset.png';
    } else {
      frogMood = 'assets/frog_sad.png';
    }

    return SizedBox(
      height: 70,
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
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _onNavTap(4);
                      });
                    },
                    child: CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.grey[200],
                      backgroundImage: _profilePictureAsset != null
                          ? AssetImage(
                                  ProfilePictureService.getAssetPath(
                                    _profilePictureAsset!,
                                  ),
                                )
                                as ImageProvider
                          : (_profilePhotoUrl != null
                                ? NetworkImage(_profilePhotoUrl!)
                                      as ImageProvider
                                : null),
                      child:
                          (_profilePictureAsset == null &&
                              _profilePhotoUrl == null)
                          ? Icon(
                              Icons.person,
                              size: 36,
                              color: theme.brightness == Brightness.dark
                                  ? Colors.grey.shade600
                                  : Colors.black54,
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text("$name", style: theme.textTheme.displayMedium),
              ],
            ),
          ),

          // Center (treats + general streak, always rendered)
          Align(
            alignment: Alignment.center,
            child: Row(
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
                        'Treats: $_treats',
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
                const SizedBox(width: 12),
                // Achievements chips (unlocked only)
                if (_achievements.isNotEmpty)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: _achievements.values
                        .where((a) => a.unlocked)
                        .map(
                          (a) => Container(
                            margin: const EdgeInsets.only(left: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.amber.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.amber.withOpacity(0.4),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.emoji_events,
                                  color: Colors.blue,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  a.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
              ],
            ),
          ),

          // Right side (frog)
          Align(
            alignment: Alignment.centerRight,
            child: Image.asset(
              frogMood,
              height: 60,
              gaplessPlayback: true, // Prevent flicker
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
    bool isCompleted = _completed[index];
    bool isOptional = _habits[index]['optional'] ?? false;
    final title = (_habits[index]['title'] as String?) ?? '';
    
    // Get time to complete or estimated time
    final timeToComplete = _habits[index]['timeToComplete'] ?? 'N/A';
    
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
            backgroundColor: Colors.blue,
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
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1F2E),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isCompleted
                  ? Colors.green.withOpacity(0.3)
                  : Colors.white.withOpacity(0.1),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Large circular indicator
              GestureDetector(
                onTap: () {
                  _updateHabitStatus(index, !isCompleted);
                },
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted
                        ? Colors.green.withOpacity(0.2)
                        : const Color(0xFFFFB800).withOpacity(0.15),
                    border: Border.all(
                      color: isCompleted
                          ? Colors.green
                          : const Color(0xFFFFB800),
                      width: 2.5,
                    ),
                  ),
                  child: Center(
                    child: isCompleted
                        ? const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 28,
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Habit title and subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isCompleted ? 'Completed at ${_getCompletionTime(index)}' : 'Target: $timeToComplete',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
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
        final theme = Theme.of(context);
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(16),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit['title'] ?? '',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (habit['notes'] != null &&
                        habit['notes'].toString().isNotEmpty)
                      Text(
                        "📝 Notes: ${habit['notes']}",
                        style: const TextStyle(color: Colors.white70),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      "🔥 Streak: $liveStreak days",
                      style: const TextStyle(color: Colors.white70),
                    ),
                    Text(
                      "📅 Created: ${habit['createdAt'] ?? 'Unknown'}",
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close),
                        label: const Text("Close"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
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
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add Note',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: controller,
                    maxLines: 3,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Note',
                      labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: theme.colorScheme.primary,
                          width: 2,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.05),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white70,
                        ),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _habits[index]['notes'] = controller.text;
                          });
                          Navigator.pop(ctx);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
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
      'streak': 0,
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

  /// Get completion time display
  String _getCompletionTime(int index) {
    final habit = _habits[index];
    final completionTime = habit['completionTime'];
    
    if (completionTime != null) {
      try {
        final time = TimeOfDay.fromDateTime(
          DateTime.parse(completionTime.toString()),
        );
        return time.format(context);
      } catch (e) {
        return '7:30 AM';
      }
    }
    return '7:30 AM';
  }
}
