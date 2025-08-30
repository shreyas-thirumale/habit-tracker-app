import 'package:flutter/material.dart';
import 'package:frontend/data/mock_data.dart';
import 'package:frontend/shared_components/continue_button.dart'; // Reused
import 'package:frontend/shared_components/themed_image.dart'; // New import
import 'package:frontend/features/agent/presentation/widgets/prompt_header.dart'; // New import
import 'package:frontend/features/agent/presentation/widgets/approach_selection_chips.dart'; // New import
import 'package:frontend/routes/routes.dart'; // New import

class AgentPromptScreen extends StatefulWidget {
  const AgentPromptScreen({super.key});

  @override
  State<AgentPromptScreen> createState() => _AgentPromptScreenState();
}

class _AgentPromptScreenState extends State<AgentPromptScreen> {
  Set<String> _selectedApproaches = {};
  late String selectedGoal;
  List<String> _approaches = [];

  final Map<String, IconData> approachIcons = {
    'Gym': Icons.fitness_center,
    'Yoga': Icons.self_improvement,
    'Walking': Icons.directions_walk,
    'Cardio': Icons.favorite,
    'Nutrition': Icons.apple,
    'Sleep Routine': Icons.nightlight_round,
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String) {
      selectedGoal = args;
      final foundGoal = MockData.goals.where((g) => g['label'] == selectedGoal);
      final goalData = foundGoal.isNotEmpty
          ? foundGoal.first
          : MockData.goals.isNotEmpty
              ? MockData.goals[0]
              : {'label': '', 'approaches': []};
      _approaches = (goalData['approaches'] as List)
          .map((a) => a['label'] as String)
          .toList();
      if (!_approaches.contains('Nutrition')) _approaches.add('Nutrition');
      if (!_approaches.contains('Sleep Routine')) {
        _approaches.add('Sleep Routine');
      }
    }
  }

  void _onApproachSelected(String approach, bool isSelected) {
    setState(() {
      if (isSelected) {
        _selectedApproaches.add(approach);
      } else {
        _selectedApproaches.remove(approach);
      }
    });
  }

  void _onContinuePressed() {
    Navigator.pushNamed(
      context,
      Routes.timelineSelection,
      arguments: {
        'goal': selectedGoal,
        'approaches': _selectedApproaches.toList(),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const PromptHeader(
                title: 'How do you want to approach this?',
                subtitle: "Choose one or more ways you\'d like to make progress",
              ),
              ApproachSelectionChips(
                approaches: _approaches,
                approachIcons: approachIcons,
                selectedApproaches: _selectedApproaches,
                onApproachSelected: _onApproachSelected,
              ),
              const SizedBox(height: 32),
              const ThemedImage(
                imagePath: 'assets/sleepcat.png',
                height: 120,
              ),
              const Spacer(),
              ContinueButton(
                label: 'Continue',
                onPressed: _selectedApproaches.isNotEmpty ? _onContinuePressed : null,
                isEnabled: _selectedApproaches.isNotEmpty,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
