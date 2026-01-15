import 'package:flutter/material.dart';
import 'calendar_grid.dart';
import 'dart:ui';

class CalendarProgressCard extends StatelessWidget {
  final Map<String, List<String>> dailyHabitCompletions;
  final Map<String, DateTime> calendarDays;
  final Function(DateTime, List<String>) onDayTap;

  const CalendarProgressCard({
    super.key,
    required this.dailyHabitCompletions,
    required this.calendarDays,
    required this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.purple.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.purple.withOpacity(0.25), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondary.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: theme.colorScheme.secondary.withOpacity(0.3),
                  ),
                ),
                child: Icon(
                  Icons.calendar_month,
                  color: theme.colorScheme.secondary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '30-Day Progress Calendar',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: theme.colorScheme.secondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Tap on a day to see completed habits',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey[700],
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
          CalendarGrid(
            dailyCompletions: dailyHabitCompletions,
            calendarDays: calendarDays,
            onDayTap: onDayTap,
          ),
        ],
      ),
    );
  }
}
