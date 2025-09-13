import 'package:flutter/material.dart';

class ApproachSelectionChips extends StatelessWidget {
  final List<String> approaches;
  final Map<String, IconData> approachIcons;
  final Set<String> selectedApproaches;
  final Function(String, bool) onApproachSelected;

  const ApproachSelectionChips({
    super.key,
    required this.approaches,
    required this.approachIcons,
    required this.selectedApproaches,
    required this.onApproachSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      alignment: WrapAlignment.center,
      children: approaches
          .map(
            (approach) => ChoiceChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    approachIcons[approach] ?? Icons.check_circle_outline,
                    color: selectedApproaches.contains(approach) ? Colors.white : theme.colorScheme.primary,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    approach,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: selectedApproaches.contains(approach)
                          ? Colors.white
                          : theme.textTheme.bodyLarge?.color ?? Colors.black,
                      fontSize: 16,
                    ),
                  ),
                  if (selectedApproaches.contains(approach)) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.check_circle, color: Colors.white, size: 20),
                  ],
                ],
              ),
              selected: selectedApproaches.contains(approach),
              selectedColor: theme.colorScheme.primary,
              backgroundColor: Colors.grey.shade200,
              onSelected: (isSelected) {
                onApproachSelected(approach, isSelected);
              },
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              labelStyle: const TextStyle(fontSize: 16),
            ),
          )
          .toList(),
    );
  }
}

