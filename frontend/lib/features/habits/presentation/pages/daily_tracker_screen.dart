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
                          ? Icon(Icons.person, size: 36, color: Colors.black54)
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
                                  color: Colors.orange,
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
    bool isSleepHabit = _habits[index]['title']
        .toString()
        .toLowerCase()
        .contains('sleep');
    bool isCompleted = _completed[index];
    bool isRedeemed = _habits[index]['redeemed'] ?? false;
    bool isOptional = _habits[index]['optional'] ?? false;
    final title = (_habits[index]['title'] as String?) ?? '';
    final streak = _habits[index]['streak'];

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
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: 120, // Minimum height to prevent too small cards
          ),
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
                              : (isSleepHabit
                                    ? Colors.deepPurple
                                    : Colors.black),
                          decoration: isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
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
                          if (streak > 0)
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

                // Mini calendar showing completion history
                Padding(
                  padding: const EdgeInsets.only(left: 8.0, top: 8.0),
                  child: MiniCalendarGrid(
                    completedDays: _getCompletedDays(index),
                    habitTitle: title,
                  ),
                ),

                // Habit type and timer info moved below calendar
                if (overdueResult.overdue && !isCompleted && !isOptional)
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 8.0, top: 8.0),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 14,
                              color: Colors.orange.shade700,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: (streak > 0)
                                  ? Text(
                                      'Habit Type: Must-Do. Complete now to keep your streak!',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: Colors.orange.shade700,
                                            fontStyle: FontStyle.italic,
                                            fontSize: 14,
                                          ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                    )
                                  : Text(
                                      'Habit Type: Must-Do',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: Colors.orange.shade700,
                                            fontStyle: FontStyle.italic,
                                            fontSize: 14,
                                          ),
                                      overflow: TextOverflow.ellipsis,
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
                        padding: const EdgeInsets.only(left: 8.0, top: 8.0),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 14,
                              color: const Color.fromARGB(255, 0, 123, 245),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Habit Type: Optional. Take your time, relax.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: const Color.fromARGB(255, 0, 110, 245),
                                  fontStyle: FontStyle.italic,
                                  fontSize: 14,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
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
                    padding: const EdgeInsets.only(left: 7.0, top: 8.0),
                    child: OverdueTimer(),
                  ),
              ],
            ),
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
}
