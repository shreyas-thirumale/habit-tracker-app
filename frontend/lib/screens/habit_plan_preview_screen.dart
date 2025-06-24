import 'package:flutter/material.dart';
import '../base.dart';
import '../data/mock_data.dart';

class HabitPlanPreviewScreen extends StatelessWidget {
  const HabitPlanPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args == null || args is! Map) {
      return const Scaffold(
        body: Center(
          child: Text(
            'No data passed to this screen. Please restart the flow.',
            style: TextStyle(color: Colors.red, fontSize: 18),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    
    final String selectedGoal = args['goal'] as String? ?? '';
    final String selectedApproach = args['approach'] as String? ?? '';
    final String selectedTimeline = args['timeline'] as String? ?? '';
    
    if (selectedGoal.isEmpty || selectedApproach.isEmpty || selectedTimeline.isEmpty) {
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
    
    print('Plan Preview lookup: goal=$selectedGoal, approach=$selectedApproach');
    
    // Find the goal data
    final foundGoal = MockData.goals.where((g) => g['label'] == selectedGoal);
    final goalData = foundGoal.isNotEmpty ? foundGoal.first : MockData.goals.isNotEmpty ? MockData.goals[0] : {'label': '', 'approaches': []};
    
    final approaches = goalData['approaches'] as List<Map<String, dynamic>>;
    print('Approaches found: ${approaches.length}');
    
    if (approaches.isNotEmpty) {
      // Find the approach data
      Map<String, dynamic> approachData;
      try {
        final foundApproach = approaches.where((a) => a['label'] == selectedApproach);
        if (foundApproach.isNotEmpty) {
          approachData = foundApproach.first;
        } else {
          approachData = approaches[0];
        }
      } catch (e) {
        print('Error finding approach: $e');
        approachData = approaches[0];
      }
      
      final List habits = approachData['habits'] as List;
      print('Habits found: ${habits.length}');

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
                  onPressed: () {
                    try {
                      Navigator.pushNamed(
                        context,
                        '/coach',
                        arguments: {
                          'goal': selectedGoal,
                          'approach': selectedApproach,
                          'timeline': selectedTimeline,
                          'habits': habits,
                        },
                      );
                    } catch (e) {
                      print('Navigation error: $e');
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Navigation failed. Please try again.'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: const Text(
                    'Confirm Plan',
                    style: AppStyles.buttonText,
                  ),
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
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {},
                ),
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
} 