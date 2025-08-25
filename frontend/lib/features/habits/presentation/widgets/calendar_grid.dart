import 'package:flutter/material.dart';

class CalendarGrid extends StatelessWidget {
  final Map<String, List<String>> dailyCompletions;
  final Map<String, DateTime> calendarDays;
  final Function(DateTime, List<String>)? onDayTap;

  const CalendarGrid({
    super.key,
    required this.dailyCompletions,
    required this.calendarDays,
    this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final days = calendarDays.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    return Column(
      children: [
        // Calendar header
        Row(
          children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
              .map(
                (day) => Expanded(
                  child: Text(
                    day,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 12),
        // Calendar grid
        ...List.generate((days.length / 7).ceil(), (weekIndex) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              children: List.generate(7, (dayIndex) {
                final index = weekIndex * 7 + dayIndex;
                if (index >= days.length) {
                  return const Expanded(child: SizedBox());
                }

                final date = days[index].value;
                final dateKey = days[index].key;
                final completedHabits = dailyCompletions[dateKey] ?? [];
                final isToday = date.isAtSameMomentAs(
                  DateTime(
                    DateTime.now().year,
                    DateTime.now().month,
                    DateTime.now().day,
                  ),
                );
                final isPast = date.isBefore(DateTime.now());

                return Expanded(
                  child: GestureDetector(
                    onTap: onDayTap != null
                        ? () => onDayTap!(date, completedHabits)
                        : null,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      height: 40,
                      decoration: BoxDecoration(
                        color: _getDayColor(completedHabits, isToday, isPast),
                        borderRadius: BorderRadius.circular(8),
                        border: isToday
                            ? Border.all(
                                color: theme.colorScheme.primary,
                                width: 2,
                              )
                            : null,
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Text(
                              '${date.day}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: _getDayTextColor(
                                  completedHabits,
                                  isToday,
                                  isPast,
                                ),
                              ),
                            ),
                          ),
                          if (completedHabits.isNotEmpty)
                            Positioned(
                              top: 2,
                              right: 2,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ],
    );
  }

  // Add method to get day color based on completion status
  Color _getDayColor(List<String> completedHabits, bool isToday, bool isPast) {
    if (completedHabits.isNotEmpty) {
      return Colors.green.withOpacity(0.3);
    } else if (isToday) {
      return Colors.blue.withOpacity(0.1);
    } else if (isPast) {
      return Colors.grey.withOpacity(0.1);
    } else {
      return Colors.transparent;
    }
  }

  // Add method to get day text color
  Color _getDayTextColor(
    List<String> completedHabits,
    bool isToday,
    bool isPast,
  ) {
    if (completedHabits.isNotEmpty) {
      return Colors.green.shade800;
    } else if (isToday) {
      return Colors.blue.shade800;
    } else if (isPast) {
      return Colors.grey.shade600;
    } else {
      return Colors.grey.shade400;
    }
  }
}
