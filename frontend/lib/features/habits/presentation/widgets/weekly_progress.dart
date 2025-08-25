import 'package:flutter/material.dart';

class WeeklyProgress extends StatelessWidget {
  final int completed;
  final int total;

  const WeeklyProgress({
    super.key,
    required this.completed,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final rate = total > 0 ? completed / total : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Weekly Progress', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        LinearProgressIndicator(value: rate),
        const SizedBox(height: 4),
        Text('$completed / $total habits completed'),
      ],
    );
  }
}
