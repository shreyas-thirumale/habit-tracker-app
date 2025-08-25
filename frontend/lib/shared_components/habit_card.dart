import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class HabitCard extends StatelessWidget {
  final Map<String, dynamic> habit;
  final bool isCompleted;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback onAddNote;
  final ValueChanged<bool> onToggleCompleted;
  final VoidCallback onTap;

  const HabitCard({
    super.key,
    required this.habit,
    required this.isCompleted,
    required this.onDelete,
    required this.onEdit,
    required this.onAddNote,
    required this.onToggleCompleted,
    required this.onTap,
  });

  bool get isSleepHabit =>
      habit['title']?.toString().toLowerCase().contains('sleep') ?? false;

  IconData _getHabitIcon(String? category) {
    // Keep your icon mapping logic
    return Icons.check_circle; // placeholder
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
                : const Color(0xFFF0F4F2),
            borderRadius: BorderRadius.circular(16),
            border: isCompleted
                ? Border.all(color: Colors.green.withOpacity(0.3), width: 1)
                : null,
            boxShadow: isCompleted
                ? [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.1),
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
            ],
          ),
        ),
      ),
    );
  }
}
