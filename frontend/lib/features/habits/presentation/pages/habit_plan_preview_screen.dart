import 'package:flutter/material.dart';
import 'package:frontend/base.dart';
import 'package:frontend/data/mock_data.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/services/logger.dart';

class HabitPlanPreviewScreen extends StatefulWidget {
  const HabitPlanPreviewScreen({super.key});

  @override
  State<HabitPlanPreviewScreen> createState() => _HabitPlanPreviewScreenState();
}

class _HabitPlanPreviewScreenState extends State<HabitPlanPreviewScreen> {
  bool _saving = false;
  String selectedGoal = '';
  String selectedApproach = '';
  String selectedTimeline = '';
  List habits = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadArguments();
    });
  }

  void _loadArguments() {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is Map) {
      setState(() {
        selectedGoal = args['goal'] as String? ?? '';
        selectedApproach = args['approach'] as String? ?? '';
        selectedTimeline = args['timeline'] as String? ?? '';
        habits = args['habits'] as List? ?? [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (selectedGoal.isEmpty ||
        selectedApproach.isEmpty ||
        selectedTimeline.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text(
            'Missing required data. Please restart the flow.',
            style: TextStyle(color: Colors.red, fontSize: 18),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    Log.i(
      'Plan Preview lookup: goal=$selectedGoal, approach=$selectedApproach',
    );

    // Find the goal data
    final foundGoal = MockData.goals.where((g) => g['label'] == selectedGoal);
    final goalData = foundGoal.isNotEmpty
        ? foundGoal.first
        : MockData.goals.isNotEmpty
        ? MockData.goals[0]
        : {'label': '', 'approaches': []};

    final approaches = goalData['approaches'] as List<Map<String, dynamic>>;
    Log.i('Approaches found: ${approaches.length}');

    if (approaches.isNotEmpty) {
      // Find the approach data
      Map<String, dynamic> approachData;
      try {
        final foundApproach = approaches.where(
          (a) => a['label'] == selectedApproach,
        );
        if (foundApproach.isNotEmpty) {
          approachData = foundApproach.first;
        } else {
          approachData = approaches[0];
        }
      } catch (e) {
        Log.e('Error finding approach', e);
        approachData = approaches[0];
      }

      final List currentHabits = approachData['habits'] as List;
      Log.i('Habits found: ${currentHabits.length}');

      // Ensure habits to be saved are not empty if previewing habits
      if (habits.isEmpty && currentHabits.isNotEmpty) {
        habits = List<Map<String, dynamic>>.from(currentHabits);
      }

      return BaseScreen(
        showAppBar: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 24),
              const Text(
                "Here's your habit plan.",
                style: AppStyles.largeTitle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Feel free to edit before we begin.',
                style: AppStyles.subtitle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ...habits.map((habit) => _buildHabitCard(habit)).toList(),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: _addAnotherHabit,
                child: _buildAddHabitRow(),
              ),
              const SizedBox(height: 32),
              Center(
                child: SizedBox(
                  width: 420,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.only(right: 0.0, bottom: 24.0),
                            child: Text(
                              'Looks great!\nReady to go?',
                              style: AppStyles.motivational,
                              textAlign: TextAlign.left,
                            ),
                          ),
                        ),
                      ),
                      Image.asset(
                        'assets/habitplanavatar.png',
                        height: 140,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 140,
                            width: 140,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.person,
                              size: 60,
                              color: Colors.grey,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: AppStyles.primaryButton,
                  onPressed: _saving ? null : _saveHabitsAndNavigate,
                  child: _saving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Confirm Plan', style: AppStyles.buttonText),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      );
    } else {
      Log.w('No approaches found for goal: $selectedGoal');
      return const Scaffold(
        body: Center(
          child: Text(
            'No approaches found for the selected goal. Please restart the flow.',
            style: TextStyle(color: Colors.red, fontSize: 18),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
  }

  Widget _buildHabitCard(Map habit) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '${habit['title']} - ${habit['frequency']}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.edit), 
                  onPressed: () => _editHabit(habit),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _deleteHabit(habit),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ...((habit['days'] as List).map((d) => DayBox(d)).toList()),
                const SizedBox(width: 12),
                if (habit['title'].toString().toLowerCase().contains('read'))
                  const Text('Start with 30 min'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddHabitRow() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.deepPurpleAccent, width: 2, style: BorderStyle.solid),
        borderRadius: BorderRadius.circular(12),
        color: Colors.deepPurpleAccent.withOpacity(0.05),
      ),
      child: Row(
        children: const [
          Icon(Icons.add, color: Colors.deepPurpleAccent),
          SizedBox(width: 8),
          Text(
            'Add another habit',
            style: TextStyle(
              color: Colors.deepPurpleAccent,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  void _editHabit(Map habit) {
    // Show a dialog to edit the habit
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final titleController = TextEditingController(text: habit['title'] ?? '');
        final frequencyController = TextEditingController(text: habit['frequency'] ?? '');
        
        return AlertDialog(
          title: const Text('Edit Habit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(labelText: 'Habit Title'),
                controller: titleController,
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(labelText: 'Frequency'),
                controller: frequencyController,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                // Update the habit in the list
                setState(() {
                  habit['title'] = titleController.text.trim();
                  habit['frequency'] = frequencyController.text.trim();
                });
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _deleteHabit(Map habit) {
    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Habit'),
          content: Text('Are you sure you want to delete "${habit['title']}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  habits.removeWhere((h) => h == habit);
                });
                Navigator.of(context).pop();
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void _addAnotherHabit() {
    // Show a dialog to add a new habit
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final titleController = TextEditingController();
        final frequencyController = TextEditingController();
        
        return AlertDialog(
          title: const Text('Add New Habit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(labelText: 'Habit Title'),
                controller: titleController,
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(labelText: 'Frequency'),
                controller: frequencyController,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final newHabitTitle = titleController.text.trim();
                final newHabitFrequency = frequencyController.text.trim();
                
                if (newHabitTitle.isNotEmpty && newHabitFrequency.isNotEmpty) {
                  setState(() {
                    habits.add({
                      'title': newHabitTitle,
                      'frequency': newHabitFrequency,
                      'days': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
                      'completedToday': false,
                      'completedCount': 0,
                    });
                  });
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveHabitsAndNavigate() async {
    setState(() {
      _saving = true;
    });
    try {
      final user = AuthService.user;
      if (user != null) {
                  final userDoc = AuthService.userDoc;
        // Ensure each habit is initialized with completedToday: false
        final List<Map<String, dynamic>> habitsWithCompleted = habits.map((h) {
          final habit = Map<String, dynamic>.from(h);
          if (!habit.containsKey('completedToday')) {
            habit['completedToday'] = false;
          }
          return habit;
        }).toList();
        // Overwrite the 'habits' array field on the user document
        await userDoc.set({
          'habits': habitsWithCompleted,
        }, SetOptions(merge: true));
      }
      setState(() {
        _saving = false;
      });
      // Go to personality test before coach selection
      final coachType = await Navigator.pushNamed(context, '/personality_test');
      if (coachType != null && coachType is String) {
        Navigator.pushNamed(
          context,
          '/coach',
          arguments: {
            'goal': selectedGoal,
            'approach': selectedApproach,
            'timeline': selectedTimeline,
            'habits': habits,
            'coachType': coachType,
          },
        );
      }
    } catch (e) {
      setState(() {
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save habits: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
