import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import 'goal_screen.dart';
import 'timeline_selection_screen.dart';

class AgentPromptScreen extends StatefulWidget {
  const AgentPromptScreen({super.key});

  @override
  State<AgentPromptScreen> createState() => _AgentPromptScreenState();
}

class _AgentPromptScreenState extends State<AgentPromptScreen> {
  String? _selectedApproach;
  late String selectedGoal;
  List<String> _approaches = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String) {
      selectedGoal = args;
      final goalData = MockData.goals.firstWhere((g) => g['label'] == selectedGoal, orElse: () => MockData.goals[0]);
      _approaches = (goalData['approaches'] as List).map((a) => a['label'] as String).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushReplacementNamed(
            context,
            '/goal',
          ),
        ),
        title: const Text(''),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'How do you want to approach that?',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: _approaches.map((approach) => _buildApproachButton(approach)).toList(),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _selectedApproach != null
                    ? () {
                        Navigator.pushNamed(
                          context,
                          '/timeline',
                          arguments: {
                            'goal': selectedGoal,
                            'approach': _selectedApproach,
                          },
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedApproach != null ? Colors.deepPurpleAccent : Colors.grey.shade300,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Continue',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildApproachButton(String approach) {
    final bool selected = _selectedApproach == approach;
    return ChoiceChip(
      label: Text(approach, style: TextStyle(fontWeight: FontWeight.w600, color: selected ? Colors.white : Colors.black)),
      selected: selected,
      selectedColor: Colors.deepPurpleAccent,
      backgroundColor: Colors.grey.shade200,
      onSelected: (_) {
        setState(() {
          _selectedApproach = approach;
        });
      },
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      labelStyle: const TextStyle(fontSize: 16),
    );
  }
} 