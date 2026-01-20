import 'package:flutter/material.dart';
import 'dart:ui';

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
    final theme = Theme.of(context);
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 450),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Edit Habit',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildInputField(
                    context,
                    controller: _titleController,
                    label: 'Habit Name',
                  ),
                  const SizedBox(height: 16),
                  _buildInputField(
                    context,
                    controller: _descriptionController,
                    label: 'Description (optional)',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  _buildDropdown(
                    context,
                    value: _selectedCategory,
                    label: 'Category',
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
                  _buildDropdown(
                    context,
                    value: _selectedFrequency,
                    label: 'Frequency',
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
                        activeColor: theme.colorScheme.primary,
                      ),
                      Text(
                        'Set daily reminder',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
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
                        activeColor: theme.colorScheme.primary,
                      ),
                      Text(
                        'Optional habit',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  if (_hasReminder) ...[
                    const SizedBox(height: 16),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Reminder Time',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        _reminderTime.format(context),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                      trailing: Icon(
                        Icons.access_time,
                        color: theme.colorScheme.primary,
                      ),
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
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white70,
                        ),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: _saveHabit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                        child: const Text(
                          'Save',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
  }) {
    final theme = Theme.of(context);
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
        prefixIconColor: Colors.white.withOpacity(0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: theme.colorScheme.primary,
            width: 2,
          ),
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
      ),
    );
  }

  Widget _buildDropdown(
    BuildContext context, {
    required String value,
    required String label,
    required List<DropdownMenuItem<String>> items,
    required Function(String?) onChanged,
  }) {
    final theme = Theme.of(context);
    return DropdownButtonFormField<String>(
      value: value,
      dropdownColor: Colors.grey[900],
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: theme.colorScheme.primary,
            width: 2,
          ),
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
      ),
      items: items,
      onChanged: onChanged,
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
