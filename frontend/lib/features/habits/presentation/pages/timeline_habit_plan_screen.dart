import 'package:flutter/material.dart';
import 'package:frontend/base.dart';

class TimelineHabitPlanScreen extends StatefulWidget {
  const TimelineHabitPlanScreen({super.key});

  @override
  State<TimelineHabitPlanScreen> createState() => _TimelineHabitPlanScreenState();
}

class _TimelineHabitPlanScreenState extends State<TimelineHabitPlanScreen> {
  String _selectedTimeline = 'Daily';
  final List<String> _timelines = ['Daily', 'Weekly', 'Monthly'];

  final List<_Habit> _habits = [
    _Habit('Drink Water', '3x/day'),
    _Habit('Exercise', '1x/day'),
    _Habit('Read Book', '30 min/day'),
  ];

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            const Text(
              'Select Timeline',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            DropdownButton<String>(
              value: _selectedTimeline,
              items: _timelines.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedTimeline = newValue!;
                });
              },
            ),
            const SizedBox(height: 32),
            const Text(
              'Habit Plan Preview',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ..._habits.map((habit) => Row(
              children: [
                Checkbox(
                  value: habit.checked,
                  onChanged: (bool? value) {
                    setState(() {
                      habit.checked = value ?? false;
                    });
                  },
                ),
                Text(habit.name, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 12),
                Text('(${habit.frequency})', style: const TextStyle(color: Colors.grey)),
              ],
            )),
          ],
        ),
      ),
    );
  }
}

class _Habit {
  final String name;
  final String frequency;
  bool checked;
  _Habit(this.name, this.frequency, [this.checked = false]);
} 