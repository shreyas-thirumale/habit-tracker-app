import 'package:flutter/material.dart';

class MotivationalCard extends StatelessWidget {
  final int currentStreak;

  const MotivationalCard({super.key, required this.currentStreak});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withOpacity(0.12),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.purple[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.pets, size: 32, color: Colors.purple),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              currentStreak > 0
                  ? 'Good job! You\'ve been consistent for $currentStreak days!'
                  : 'Don\'t give up! Start again and build your streak!',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
