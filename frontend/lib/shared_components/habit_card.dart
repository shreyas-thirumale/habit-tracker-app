import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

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
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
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
                ? Border.all(
              color: Colors.orange.withOpacity(0.5),
              width: 2,
            )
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

                  // 🔥 Streak badge
                  if (streak > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.orange.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '🔥 $streak',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Colors.orange,
                            ),
                          ),
                          if (isAtRisk) ...[
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.8),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'at risk',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],

                  // ⚠️ overdue warning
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

              // ℹ️ overdue hint
              if (isOverdue && !isCompleted)
                Padding(
                  padding: const EdgeInsets.only(left: 8.0, top: 4.0),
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
