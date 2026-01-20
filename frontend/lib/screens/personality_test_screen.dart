import 'package:flutter/material.dart';
import '../shared_components/shared_components.dart';

class PersonalityTestScreen extends StatefulWidget {
  const PersonalityTestScreen({super.key});

  @override
  State<PersonalityTestScreen> createState() => _PersonalityTestScreenState();
}

class _PersonalityTestScreenState extends State<PersonalityTestScreen> {
  late ScrollController _scrollController;
  
  final List<String> _questions = [
    "When you're feeling unmotivated, what tends to get you back on track?",
    "How do you usually respond to failure or setbacks?",
    "Which of these quotes resonates the most with you?",
    "How do you usually talk to yourself when trying to stay consistent?",
    "What motivates you the most?",
    "What do you need from a coach?",
    "If you skip a habit, what kind of message helps most?",
  ];

  final List<List<String>> _options = [
    [
      "A reminder of my purpose or beliefs",
      "A powerful quote or challenge",
      "Gentle encouragement or rest",
      "A new idea or a spark of curiosity",
    ],
    [
      "I try to reflect and forgive myself",
      "I double down and push harder",
      "I step back and regroup slowly",
      "I ask questions and learn from it",
    ],
    [
      "Let yourself be guided by grace.",
      "Suffer now and live the rest of your life as a champion.",
      "Take a breath. You've got this.",
      "Somewhere, something incredible is waiting to be known.",
    ],
    [
      "I'm not alone. I'm being supported.",
      "No excuses. Get it done.",
      "It’s okay. One step at a time.",
      "Let’s explore how this fits into the bigger picture.",
    ],
    [
      "Spiritual growth or inner alignment",
      "Grit and personal toughness",
      "Kindness and stability",
      "Wonder, growth, and learning",
    ],
    [
      "A calm presence with spiritual wisdom",
      "Intensity and honesty — even if it’s harsh",
      "Compassion and emotional support",
      "Thoughtful, inspiring perspective",
    ],
    [
      "Let’s reset. Grace is part of growth.",
      "No excuses. Get back at it now.",
      "It’s okay. Let’s try again tomorrow.",
      "Here’s a new way to look at it — keep learning.",
    ],
  ];

  // A, B, C, D mapping for each option
  final List<List<String>> _optionLetters = [
    ["A", "B", "C", "D"],
    ["A", "B", "C", "D"],
    ["A", "B", "C", "D"],
    ["A", "B", "C", "D"],
    ["A", "B", "C", "D"],
    ["A", "B", "C", "D"],
    ["A", "B", "C", "D"],
  ];

  List<int?> _selectedOptions = List.filled(7, null);

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFFCF9F4),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(
          color: theme.brightness == Brightness.dark
              ? Colors.white
              : Colors.black,
        ),
      ),
      body: Scrollbar(
        controller: _scrollController,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 600),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  const TestHeader(
                    title: 'Coach Match Personality Test',
                    description: "Everyone builds habits differently. Some need a push. Others need a hug. Let's figure out what kind of coach works best for you.\n\nTake a minute to answer these questions — your responses will help us pair you with the coach who will keep you motivated and aligned with your deeper goals.",
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Everyone builds habits differently. Some need a push. Others need a hug. Let’s figure out what kind of coach works best for you.\n\nTake a minute to answer these questions — your responses will help us pair you with the coach who will keep you motivated and aligned with your deeper goals.",
                    style: theme.textTheme.bodyLarge?.copyWith(fontSize: 16, color: Colors.grey[800]),
                  ),
                  const SizedBox(height: 24),
                  ...List.generate(_questions.length, (qIdx) {
                    return QuestionCard(
                      question: _questions[qIdx],
                      options: _options[qIdx],
                      selectedOption: _selectedOptions[qIdx],
                      onOptionSelected: (optIdx) {
                        setState(() {
                          _selectedOptions[qIdx] = optIdx;
                        });
                      },
                      questionNumber: qIdx + 1,
                    );
                  }),
                  const SizedBox(height: 16),
                  ContinueButton(
                    label: 'Continue',
                    onPressed: _selectedOptions.every((e) => e != null)
                        ? () {
                            final coachType = _calculateCoachType();
                            Navigator.pop(context, coachType);
                          }
                        : null,
                    isEnabled: _selectedOptions.every((e) => e != null),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _calculateCoachType() {
    // Tally answers
    final tally = {'A': 0, 'B': 0, 'C': 0, 'D': 0};
    for (int i = 0; i < _selectedOptions.length; i++) {
      final letter = _optionLetters[i][_selectedOptions[i] ?? 0];
      tally[letter] = (tally[letter] ?? 0) + 1;
    }
    // Find max
    final maxCount = tally.values.reduce((a, b) => a > b ? a : b);
    final topLetters = tally.entries.where((e) => e.value == maxCount).map((e) => e.key).toList();
    if (topLetters.length == 1) {
      return _coachForLetter(topLetters.first);
    }
    // Tie-breakers
    if (topLetters.contains('A') && topLetters.contains('C')) return _coachForLetter('A');
    if (topLetters.contains('B') && topLetters.contains('D')) return _coachForLetter('B');
    if (topLetters.contains('C') && topLetters.contains('D')) return _coachForLetter('D');
    if (topLetters.contains('A') && topLetters.contains('D')) return _coachForLetter('A');
    // Default to first
    return _coachForLetter(topLetters.first);
  }

  String _coachForLetter(String letter) {
    switch (letter) {
      case 'A':
        return 'Faith Coach';
      case 'B':
        return 'David Goggins';
      case 'C':
        return 'Soft Coach';
      case 'D':
        return 'Carl Sagan';
      default:
        return 'Faith Coach';
    }
  }
} 