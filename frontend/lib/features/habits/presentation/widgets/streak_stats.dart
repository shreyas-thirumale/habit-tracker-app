import 'package:flutter/material.dart';

class StreakStats extends StatelessWidget {
  final int currentStreak;
  final int longestStreak;
  final int missedDays;

  const StreakStats({
    super.key,
    required this.currentStreak,
    required this.longestStreak,
    required this.missedDays,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStat('Current', currentStreak),
        _buildStat('Longest', longestStreak),
        _buildStat('Missed', missedDays),
      ],
    );
  }

  Widget _buildStat(String label, int value) {
    return Column(
      children: [
        Text(
          '$value',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Text(label),
      ],
    );
  }
}
