/// Simple goal progress bar.
import 'package:flutter/material.dart';

/// A horizontal progress indicator with configurable height.
class GoalProgress extends StatelessWidget {
  /// Value in [0..1].
  final double value;

  /// Visual height of the bar.
  final double height;

  const GoalProgress({
    super.key,
    required this.value,
    this.height = 8,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        minHeight: height,
        value: value.clamp(0.0, 1.0),
        backgroundColor: theme.colorScheme.surfaceVariant,
      ),
    );
  }
}


