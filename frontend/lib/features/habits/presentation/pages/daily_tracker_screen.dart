import 'package:flutter/material.dart';
import 'package:frontend/base.dart';
import 'package:frontend/shared_components/bottom_nav_bar.dart';
import 'package:frontend/features/companion/services/treats_service.dart';
import 'package:frontend/shared_components/habit_card.dart';
import 'package:frontend/features/habits/services/user_service.dart';
import 'package:frontend/controller/navigation_controller.dart';
import 'package:frontend/shared_components/section_header.dart';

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

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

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

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          children: [
            _buildGreetingHeader(theme, _userService.getUserName()),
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
              child: _userService.isHabitsEmpty()
                  ? _buildEmptyState(theme)
                  : ListView(
                      physics: const BouncingScrollPhysics(),
                      children: [
                        // Today's Habits Section
                        if (incompleteHabitIndices.isNotEmpty) ...[
                          SectionHeader(
                            theme: theme,
                            title: "Today's Habits",
                            icon: Icons.today,
                            color: theme.colorScheme.primary,
                          ),

                          const SizedBox(height: 12),
                          ...incompleteHabitIndices.map(
                            (index) => AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              transitionBuilder: (child, animation) {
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
                              key: ValueKey('incomplete_$index'),
                              child: HabitCard(
                                habit: _userService.getHabits()[index],
                                isCompleted: _userService.getCompleted()[index],
                                onDelete: () => _deleteHabit(index),
                                onEdit: () => _editHabit(index),
                                onAddNote: () => _addNoteToHabit(index),
                                onToggleCompleted: (val) async {
                                  await _userService.updateHabitStatus(
                                    index,
                                    val,
                                  );
                                  setState(() {});
                                },
                                onTap: () => _showHabitDetails(
                                  context,
                                  _userService.getHabits()[index],
                                ),
                              ),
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
                          SectionHeader(
                            theme: theme,
                            title: "Finished Habits",
                            icon: Icons.check_circle,
                            color: Colors.green,
                          ),
                          const SizedBox(height: 12),
                          ...completedHabitIndices.map(
                            (index) => AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              transitionBuilder: (child, animation) {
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
                              key: ValueKey('completed_$index'),
                              child: HabitCard(
                                habit: _userService.getHabits()[index],
                                isCompleted: _userService.getCompleted()[index],
                                onDelete: () => _deleteHabit(index),
                                onEdit: () => _editHabit(index),
                                onAddNote: () => _addNoteToHabit(index),
                                onToggleCompleted: (val) async {
                                  await _userService.updateHabitStatus(
                                    index,
                                    val,
                                  );
                                  setState(() {});
                                },
                                onTap: () => _showHabitDetails(
                                  context,
                                  _userService.getHabits()[index],
                                ),
                              ),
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
          future: _treatService.getTreats(),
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
    final _habits = _userService.getHabits();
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
                _userService.deleteHabit(index);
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
