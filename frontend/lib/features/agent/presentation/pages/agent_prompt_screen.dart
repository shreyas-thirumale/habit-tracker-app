import 'package:flutter/material.dart';
import 'package:frontend/data/mock_data.dart';

class AgentPromptScreen extends StatefulWidget {
  const AgentPromptScreen({super.key});

  @override
  State<AgentPromptScreen> createState() => _AgentPromptScreenState();
}

class _AgentPromptScreenState extends State<AgentPromptScreen> {
  Set<String> _selectedApproaches = {}; // Changed to Set for multiple selection
  late String selectedGoal;
  List<String> _approaches = [];

  // Map approach labels to icons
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
      // Add extra approaches if not present
      if (!_approaches.contains('Nutrition')) _approaches.add('Nutrition');
      if (!_approaches.contains('Sleep Routine'))
        _approaches.add('Sleep Routine');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 12),
              Text(
                'How do you want to approach this?',
                style: theme.textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                "Choose one or more ways you'd like to make progress",
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: Colors.grey[700],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              // Use Wrap and ChoiceChip for approach selection
              Wrap(
                spacing: 16,
                runSpacing: 16,
                alignment: WrapAlignment.center,
                children: _approaches
                    .map((approach) => _buildApproachChip(approach, theme))
                    .toList(),
              ),
              const SizedBox(height: 32),
              // Cat image
              Center(
                child: Image.asset(
                  'assets/sleepcat.png',
                  height: 120,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 120,
                      width: 120,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.pets,
                        size: 60,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              ),
              const Spacer(),
              // Continue button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _selectedApproaches.isNotEmpty
                      ? () {
                          Navigator.pushNamed(
                            context,
                            '/timeline',
                            arguments: {
                              'goal': selectedGoal,
                              'approaches': _selectedApproaches
                                  .toList(), // Pass as list
                            },
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedApproaches.isNotEmpty
                        ? theme.colorScheme.primary
                        : Colors.grey.shade300,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Continue',
                    style: theme.textTheme.labelLarge?.copyWith(fontSize: 20),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildApproachChip(String approach, ThemeData theme) {
    final bool selected = _selectedApproaches.contains(approach);
    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            approachIcons[approach] ?? Icons.check_circle_outline,
            color: selected ? Colors.white : theme.colorScheme.primary,
            size: 22,
          ),
          const SizedBox(width: 8),
          Text(
            approach,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: selected
                  ? Colors.white
                  : theme.textTheme.bodyLarge?.color ?? Colors.black,
              fontSize: 16,
            ),
          ),
          // Add checkmark for selected approaches
          if (selected) ...[
            const SizedBox(width: 8),
            Icon(Icons.check_circle, color: Colors.white, size: 20),
          ],
        ],
      ),
      selected: selected,
      selectedColor: theme.colorScheme.primary,
      backgroundColor: Colors.grey.shade200,
      onSelected: (isSelected) {
        setState(() {
          if (isSelected) {
            _selectedApproaches.add(approach);
          } else {
            _selectedApproaches.remove(approach);
          }
        });
      },
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      labelStyle: const TextStyle(fontSize: 16),
    );
  }
}
