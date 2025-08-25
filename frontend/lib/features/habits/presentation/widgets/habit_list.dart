import 'package:flutter/material.dart';

class HabitList extends StatelessWidget {
  final List<Map<String, dynamic>> habits;
  final bool showCompleted;

  const HabitList({super.key, required this.habits, this.showCompleted = true});

  @override
  Widget build(BuildContext context) {
    if (habits.isEmpty) {
      return Text(
        showCompleted ? 'No habits completed yet' : 'All habits completed!',
        style: const TextStyle(fontStyle: FontStyle.italic),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: habits.length,
      itemBuilder: (context, index) {
        final habit = habits[index];
        return ListTile(
          leading: Icon(
            showCompleted ? Icons.check_circle : Icons.circle_outlined,
            color: showCompleted ? Colors.green : Colors.grey,
          ),
          title: Text(habit['title'] ?? ''),
          subtitle: Text(habit['frequency'] ?? ''),
        );
      },
    );
  }
}
