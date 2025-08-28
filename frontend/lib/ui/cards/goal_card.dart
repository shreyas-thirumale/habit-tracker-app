/// Card to visualize a goal and its progress.
import 'package:flutter/material.dart';
import '../progress/goal_progress.dart';

/// Displays a single goal with title, progress, and optional caption.
class GoalCard extends StatelessWidget {
  /// Goal title.
  final String title;

  /// Progress value in range [0..1].
  final double progress;

  /// Optional caption below progress bar.
  final String? caption;

  /// Optional tap handler.
  final VoidCallback? onTap;

  const GoalCard({
    super.key,
    required this.title,
    required this.progress,
    this.caption,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            GoalProgress(value: progress),
            if (caption != null) ...[
              const SizedBox(height: 8),
              Text(caption!, style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}


