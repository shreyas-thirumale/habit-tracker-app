import 'package:flutter/material.dart';

class EditHabitDialog extends StatefulWidget {
  final Map<String, dynamic> habit;
  final Function(Map<String, dynamic>) onSave;

  const EditHabitDialog({super.key, required this.habit, required this.onSave});

  @override
  State<EditHabitDialog> createState() => _EditHabitDialogState();
}

class _EditHabitDialogState extends State<EditHabitDialog> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late String _selectedFrequency;
  late String _selectedCategory;
  late TimeOfDay _reminderTime;
  bool _hasReminder = false;
  bool _isOptional = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.habit['title'] ?? '');
    _descriptionController = TextEditingController(
      text: widget.habit['description'] ?? '',
    );
    _selectedFrequency = widget.habit['frequency'] ?? 'daily';
    _selectedCategory = widget.habit['category'] ?? 'general';
    _isOptional = widget.habit['optional'] ?? false;

    // Parse reminder time if it exists
    final reminderTimeStr = widget.habit['reminderTime'];
    if (reminderTimeStr != null) {
      _hasReminder = true;
      final parts = reminderTimeStr.split(':');
      _reminderTime = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    } else {
      _reminderTime = const TimeOfDay(hour: 9, minute: 0);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Habit'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Habit Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'general', child: Text('General')),
                DropdownMenuItem(value: 'health', child: Text('Health')),
                DropdownMenuItem(value: 'fitness', child: Text('Fitness')),
                DropdownMenuItem(
                  value: 'productivity',
                  child: Text('Productivity'),
                ),
                DropdownMenuItem(value: 'learning', child: Text('Learning')),
                DropdownMenuItem(value: 'sleep', child: Text('Sleep')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedFrequency,
              decoration: const InputDecoration(
                labelText: 'Frequency',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'daily', child: Text('Daily')),
                DropdownMenuItem(value: 'weekdays', child: Text('Weekdays')),
                DropdownMenuItem(value: '3x/week', child: Text('3x/week')),
                DropdownMenuItem(value: '2x/week', child: Text('2x/week')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedFrequency = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Checkbox(
                  value: _hasReminder,
                  onChanged: (value) {
                    setState(() {
                      _hasReminder = value ?? false;
                    });
                  },
                ),
                const Text('Set daily reminder'),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Checkbox(
                  value: _isOptional,
                  onChanged: (value) {
                    setState(() {
                      _isOptional = value ?? false;
                    });
                  },
                ),
                const Text('Optional habit'),
              ],
            ),
            if (_hasReminder) ...[
              const SizedBox(height: 8),
              ListTile(
                title: const Text('Reminder Time'),
                subtitle: Text(_reminderTime.format(context)),
                trailing: const Icon(Icons.access_time),
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: _reminderTime,
                  );
                  if (time != null) {
                    setState(() {
                      _reminderTime = time;
                    });
                  }
                },
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _saveHabit, child: const Text('Save')),
      ],
    );
  }

  void _saveHabit() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a habit name')),
      );
      return;
    }

    final updatedHabit = Map<String, dynamic>.from(widget.habit);
    updatedHabit['title'] = _titleController.text.trim();
    updatedHabit['description'] = _descriptionController.text.trim();
    updatedHabit['category'] = _selectedCategory;
    updatedHabit['frequency'] = _selectedFrequency;
    updatedHabit['optional'] = _isOptional;

    if (_hasReminder) {
      updatedHabit['reminderTime'] =
          '${_reminderTime.hour.toString().padLeft(2, '0')}:${_reminderTime.minute.toString().padLeft(2, '0')}';
    } else {
      updatedHabit.remove('reminderTime');
    }

    widget.onSave(updatedHabit);
    Navigator.of(context).pop();
  }
}
