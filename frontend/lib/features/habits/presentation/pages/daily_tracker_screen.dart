import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:frontend/base.dart';
import 'package:frontend/shared_components/bottom_nav_bar.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/services/navigation_service.dart';
import 'package:frontend/routes/routes.dart';
import 'package:frontend/services/logger.dart';
import 'package:frontend/services/treats_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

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

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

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
          } catch (e) {
            Log.e('Error adding checkin record', e);
            // Continue even if checkin fails
          }
        } catch (e) {
          Log.e('Error updating Firestore', e);
          // Show a snackbar to inform user but don't block the UI
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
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

    return BaseScreen(
      showAppBar: false,
      bottomNav: BottomNavBar(currentIndex: 0, onTap: _onNavTap),
      child: _isLoading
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
                  _isLoading = true;
                  _dataLoaded = false;
                });
                _loadUserData();
              },
              child: Text('Retry'),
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
            const SizedBox(height: 24),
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
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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

  Widget _buildHabitCard(int index, ThemeData theme) {
    bool isSleepHabit = _habits[index]['title']
        .toString()
        .toLowerCase()
        .contains('sleep');
    bool isCompleted = _completed[index];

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
          ),
          SlidableAction(
            onPressed: (_) => _addNoteToHabit(index),
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
            icon: Icons.note_add,
            label: 'Add Note',
          ),
          SlidableAction(
            onPressed: (_) => _deleteHabit(index),
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Delete',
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
                : const Color(0xFFF0F4F2),
            borderRadius: BorderRadius.circular(16),
            border: isCompleted
                ? Border.all(color: Colors.green.withOpacity(0.3), width: 1)
                : null,
            boxShadow: isCompleted
                ? [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.1),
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
                      _habits[index]['title'] ?? '',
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
            ],
          ),
        ),
      ),
    );
  }

  /// Show full detail modal
  void _showHabitDetails(BuildContext context, Map<String, dynamic> habit) {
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
              constraints: const BoxConstraints(maxWidth: 400), // keeps it neat
              child: Column(
                mainAxisSize: MainAxisSize.min, // makes it wrap content height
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
                  Text("🔥 Streak: ${habit['streak'] ?? 0} days"),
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

  /// Edit habit (for simplicity, just renames)
  void _editHabit(int index) {
    final controller = TextEditingController(text: _habits[index]['title']);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Edit Habit"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: "Habit title"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _habits[index]['title'] = controller.text;
              });
              Navigator.pop(ctx);
            },
            child: const Text("Save"),
          ),
        ],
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

  /// Delete habit
  void _deleteHabit(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Habit"),
        content: const Text("Are you sure you want to delete this habit?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _habits.removeAt(index);
                _completed.removeAt(index);
              });
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Delete"),
          ),
        ],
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
