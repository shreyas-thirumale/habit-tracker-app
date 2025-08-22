import 'package:flutter/material.dart';

class ConfirmDeleteDialog extends StatelessWidget {
  final String habitName;
  final VoidCallback onConfirm;

  const ConfirmDeleteDialog({
    super.key,
    required this.habitName,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete Habit'),
      content: Text(
        'Delete habit "$habitName"? This can\'t be undone.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            onConfirm();
            Navigator.of(context).pop();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          child: const Text('Delete'),
        ),
      ],
    );
  }
}
