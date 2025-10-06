import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:frontend/shared_components/mini_calendar_grid.dart';

class HabitCard extends StatelessWidget {
  final Map<String, dynamic> habit;
  final bool isCompleted;
  final bool isOverdue;
  final bool isAtRisk;
  final int streak;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback onAddNote;
  final ValueChanged<bool> onToggleCompleted;
  final VoidCallback onTap;
  final Set<String> completedDays;

  const HabitCard({
    super.key,
    required this.habit,
    required this.isCompleted,
    required this.isOverdue,
    required this.isAtRisk,
    required this.streak,
    required this.onDelete,
    required this.onEdit,
    required this.onAddNote,
    required this.onToggleCompleted,
    required this.onTap,
    this.completedDays = const {},
  });

  bool get isSleepHabit =>
      habit['title']?.toString().toLowerCase().contains('sleep') ?? false;

  IconData _getHabitIcon(String? category) {
    // Replace with your actual icon mapping logic
    return Icons.check_circle;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Slidable(
      key: ValueKey(habit['id']),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onEdit(),
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: 'Edit',
          ),
          SlidableAction(
            onPressed: (_) => onAddNote(),
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
            icon: Icons.note_add,
            label: 'Add Note',
          ),
          SlidableAction(
            onPressed: (_) => onDelete(),
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Delete',
          ),
        ],
      ),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.only(bottom: 6), // Reduced margin
          padding: const EdgeInsets.symmetric(
            horizontal: 8.0,
            vertical: 2.0,
          ), // Reduced vertical padding
          decoration: BoxDecoration(
            color: isCompleted
                ? const Color(0xFFE8F5E8).withOpacity(0.7)
                : isOverdue
                ? const Color(0xFFFFF3E0) // amber background
                : const Color(0xFFF0F4F2),
            borderRadius: BorderRadius.circular(16),
            border: isCompleted
                ? Border.all(color: Colors.green.withOpacity(0.3), width: 1)
                : isOverdue
                ? Border.all(color: Colors.orange.withOpacity(0.5), width: 2)
                : null,
            boxShadow: isCompleted
                ? [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : isOverdue
                ? [
                    BoxShadow(
                      color: Colors.orange.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Checkbox(
                    value: isCompleted,
                    onChanged: (val) {
                      if (val != null) onToggleCompleted(val);
                    },
                    activeColor: Colors.green,
                  ),
                  Icon(
                    _getHabitIcon(habit['category']),
                    color: isCompleted ? Colors.green.shade700 : Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      habit['title'] ?? '',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isCompleted
                            ? Colors.green.shade700
                            : (isSleepHabit ? Colors.deepPurple : Colors.black),
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),

                  // ⚠️ overdue warning only (streak moved below)
                  if (isOverdue) ...[
                    const SizedBox(width: 6),
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.orange,
                      size: 20,
                    ),
                  ],

                  if (isSleepHabit)
                    Icon(
                      Icons.nightlight_round,
                      color: isCompleted
                          ? Colors.green.shade700
                          : Colors.deepPurple,
                    ),
                ],
              ),
              if (habit['completedCount'] != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8.0, top: 2.0),
                  child: Text(
                    'Completed: ${habit['completedCount']}x',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isCompleted ? Colors.green.shade600 : null,
                    ),
                  ),
                ),

              // Mini calendar showing completion history - always show like LeetCode
              Padding(
                padding: const EdgeInsets.only(
                  left: 8.0,
                  top: 4.0,
                ), // Reduced top padding
                child: MiniCalendarGrid(
                  completedDays: completedDays,
                  habitTitle: habit['title'] ?? '',
                ),
              ),

              // Habit information below the calendar grid
              Padding(
                padding: const EdgeInsets.only(
                  left: 8.0,
                  top: 4.0,
                  bottom: 2.0,
                  right: 8.0,
                ), // Reduced padding
                child: Wrap(
                  spacing: 8.0, // Horizontal spacing between items
                  runSpacing: 4.0, // Vertical spacing when wrapping
                  children: [
                    // 🔥 Streak badge (moved from header)
                    if (streak > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.orange.withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          '🔥 $streak',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.orange,
                            fontSize: 11,
                          ),
                        ),
                      ),

                    // At risk indicator (moved from header)
                    if (isAtRisk)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'at risk',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),

                    // Habit category/type
                    if (habit['category'] != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: Colors.grey.withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          habit['category'].toString().toUpperCase(),
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // ℹ️ overdue hint
              if (isOverdue && !isCompleted)
                Padding(
                  padding: const EdgeInsets.only(
                    left: 8.0,
                    top: 2.0,
                  ), // Reduced padding
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 14,
                        color: Colors.orange.shade700,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Complete now to keep your streak',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.orange.shade700,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
