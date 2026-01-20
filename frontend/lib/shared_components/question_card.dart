import 'package:flutter/material.dart';

class QuestionCard extends StatelessWidget {
  final String question;
  final List<String> options;
  final int? selectedOption;
  final ValueChanged<int> onOptionSelected;
  final int questionNumber;
  final List<String> optionLetters;

  const QuestionCard({
    super.key,
    required this.question,
    required this.options,
    required this.selectedOption,
    required this.onOptionSelected,
    required this.questionNumber,
    this.optionLetters = const ["A", "B", "C", "D"],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Q$questionNumber. $question',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(options.length, (optIdx) {
            final selected = selectedOption == optIdx;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: GestureDetector(
                onTap: () => onOptionSelected(optIdx),
                child: Container(
                  decoration: BoxDecoration(
                    color: selected
                        ? theme.colorScheme.primary.withOpacity(0.15)
                        : theme.brightness == Brightness.dark
                            ? const Color(0xFF1A1F2E)
                            : Colors.white,
                    border: Border.all(
                      color: selected ? theme.colorScheme.primary : Colors.white,
                      width: selected ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  child: Row(
                    children: [
                      Icon(
                        selected ? Icons.radio_button_checked : Icons.radio_button_off,
                        color: selected ? theme.colorScheme.primary : Colors.white,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          options[optIdx],
                          style: TextStyle(
                            fontSize: 16,
                            color: selected
                                ? theme.colorScheme.primary
                                : theme.brightness == Brightness.dark
                                    ? Colors.white
                                    : Colors.black,
                            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
