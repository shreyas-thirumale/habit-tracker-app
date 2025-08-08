import 'package:flutter/material.dart';
import '../base.dart';
import '../data/mock_data.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

        print('timeline: $selectedTimeline !!!');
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

    print(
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
    print('Approaches found: ${approaches.length}');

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
        print('Error finding approach: $e');
        approachData = approaches[0];
      }

      final List currentHabits = approachData['habits'] as List;
      print('Habits found: ${currentHabits.length}');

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
              ...currentHabits.map((habit) => _buildHabitCard(habit)).toList(),
              const SizedBox(height: 12),
              _buildAddHabitRow(),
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
      print('No approaches found for goal: $selectedGoal');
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
                IconButton(icon: const Icon(Icons.edit), onPressed: () {}),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () {},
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
    return Row(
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
    );
  }

  Future<void> _saveHabitsAndNavigate() async {
    setState(() {
      _saving = true;
    });
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final userDoc = FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid);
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
