import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:frontend/base.dart';
import 'package:frontend/data/mock_data.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/services/logger.dart';

class HabitPlanPreviewScreen extends StatefulWidget {
  const HabitPlanPreviewScreen({super.key});

  @override
  State<HabitPlanPreviewScreen> createState() => _HabitPlanPreviewScreenState();
}

class _HabitPlanPreviewScreenState extends State<HabitPlanPreviewScreen> {
  bool _saving = false;
  String selectedGoal = '';
  List<String> selectedApproaches = []; // Changed to List for multiple approaches
  String selectedTimeline = '';
  List habits = [];

  // Enhanced options for better UX
  final List<String> _frequencyOptions = [
    'Daily',
    'Weekly',
    'Monthly',
    'Custom'
  ];

  final List<String> _dayOptions = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];

  final List<String> _dayNames = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadArguments();
    });
  }

  void _loadArguments() {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is Map) {
      setState(() {
        selectedGoal = args['goal'] as String? ?? '';
        // Handle both single approach (backward compatibility) and multiple approaches
        if (args['approaches'] != null) {
          selectedApproaches = List<String>.from(args['approaches']);
        } else if (args['approach'] != null) {
          selectedApproaches = [args['approach'] as String];
        }
        selectedTimeline = args['timeline'] as String? ?? '';
        habits = args['habits'] as List? ?? [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (selectedGoal.isEmpty ||
        selectedApproaches.isEmpty ||
        selectedTimeline.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text(
            'Missing required data. Please restart the flow.',
            style: TextStyle(color: Colors.red, fontSize: 18),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    Log.i(
      'Plan Preview lookup: goal=$selectedGoal, approaches=${selectedApproaches.join(', ')}',
    );

    // Find the goal data
    final foundGoal = MockData.goals.where((g) => g['label'] == selectedGoal);
    final goalData = foundGoal.isNotEmpty
        ? foundGoal.first
        : MockData.goals.isNotEmpty
        ? MockData.goals[0]
        : {'label': '', 'approaches': []};

    final approaches = goalData['approaches'] as List<Map<String, dynamic>>;
    Log.i('Approaches found: ${approaches.length}');

    if (approaches.isNotEmpty) {
      // Combine habits from all selected approaches
      List<Map<String, dynamic>> combinedHabits = [];
      Set<String> habitTitles = {}; // To avoid duplicates
      
      for (String approachName in selectedApproaches) {
        try {
          final foundApproach = approaches.where(
            (a) => a['label'] == approachName,
          );
          if (foundApproach.isNotEmpty) {
            final approachData = foundApproach.first;
            final List approachHabits = approachData['habits'] as List;
            
            // Add habits from this approach, avoiding duplicates
            for (var habit in approachHabits) {
              if (!habitTitles.contains(habit['title'])) {
                habitTitles.add(habit['title']);
                combinedHabits.add(Map<String, dynamic>.from(habit));
              }
            }
          }
        } catch (e) {
          Log.e('Error processing approach: $approachName', e);
        }
      }

      Log.i('Combined habits from ${selectedApproaches.length} approaches: ${combinedHabits.length} total habits');

      // Ensure habits to be saved are not empty if previewing habits
      if (habits.isEmpty && combinedHabits.isNotEmpty) {
        habits = combinedHabits;
      }

      return BaseScreen(
        showAppBar: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 24),
              const Text(
                "Here's your habit plan.",
                style: AppStyles.largeTitle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Feel free to edit before we begin.',
                style: AppStyles.subtitle,
                textAlign: TextAlign.center,
              ),
              // Display selected approaches
              if (selectedApproaches.isNotEmpty) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Combined from approaches:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: selectedApproaches.map((approach) => 
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              approach,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ).toList(),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              ...habits.map((habit) => _buildHabitCard(habit)).toList(),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: _addAnotherHabit,
                child: _buildAddHabitRow(),
              ),
              const SizedBox(height: 32),
              Center(
                child: SizedBox(
                  width: 420,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.only(right: 0.0, bottom: 24.0),
                            child: Text(
                              'Looks great!\nReady to go?',
                              style: AppStyles.motivational,
                              textAlign: TextAlign.left,
                            ),
                          ),
                        ),
                      ),
                      Image.asset(
                        'assets/habitplanavatar.png',
                        height: 140,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 140,
                            width: 140,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.person,
                              size: 60,
                              color: Colors.grey,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: AppStyles.primaryButton,
                  onPressed: _saving ? null : _saveHabitsAndNavigate,
                  child: _saving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Confirm Plan', style: AppStyles.buttonText),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      );
    } else {
      Log.w('No approaches found for goal: $selectedGoal');
      return const Scaffold(
        body: Center(
          child: Text(
            'No approaches found for the selected goal. Please restart the flow.',
            style: TextStyle(color: Colors.red, fontSize: 18),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
  }

  Widget _buildHabitCard(Map habit) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${habit['title']} - ${habit['frequency']}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    tooltip: 'Edit habit',
                    onPressed: () => _editHabit(habit),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    tooltip: 'Delete habit',
                    onPressed: () => _deleteHabit(habit),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ...((habit['days'] as List).map((d) => DayBox(d)).toList()),
                const SizedBox(width: 12),
                if (habit['title'].toString().toLowerCase().contains('read'))
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Start with 30 min',
                      style: TextStyle(
                        color: Colors.orange,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddHabitRow() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.deepPurpleAccent, width: 2, style: BorderStyle.solid),
        borderRadius: BorderRadius.circular(12),
        color: Colors.deepPurpleAccent.withOpacity(0.05),
      ),
      child: Row(
        children: const [
          Icon(Icons.add, color: Colors.deepPurpleAccent),
          SizedBox(width: 8),
          Text(
            'Add another habit',
            style: TextStyle(
              color: Colors.deepPurpleAccent,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  void _editHabit(Map habit) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final titleController = TextEditingController(text: habit['title'] ?? '');
        String selectedFrequency = habit['frequency'] ?? 'Daily';
        List<String> selectedDays = List<String>.from(habit['days'] ?? ['Mon', 'Tue', 'Wed', 'Thu', 'Fri']);
        final theme = Theme.of(context);
        
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: const EdgeInsets.all(16),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 500),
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
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Edit Habit',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 24),
                          TextField(
                            decoration: InputDecoration(
                              labelText: 'Habit Title',
                              labelStyle: const TextStyle(color: Colors.white70),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFF2196F3),
                                  width: 2,
                                ),
                              ),
                              filled: true,
                              fillColor: Colors.white.withOpacity(0.1),
                            ),
                            style: const TextStyle(color: Colors.white),
                            controller: titleController,
                            autofocus: true,
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            decoration: InputDecoration(
                              labelText: 'Frequency',
                              labelStyle: const TextStyle(color: Colors.white70),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFF2196F3),
                                  width: 2,
                                ),
                              ),
                              filled: true,
                              fillColor: Colors.white.withOpacity(0.1),
                            ),
                            value: selectedFrequency,
                            items: _frequencyOptions.map((String frequency) {
                              return DropdownMenuItem<String>(
                                value: frequency,
                                child: Text(frequency, style: const TextStyle(color: Colors.black87)),
                              );
                            }).toList(),
                            onChanged: (String? newValue) {
                              setDialogState(() {
                                selectedFrequency = newValue!;
                              });
                            },
                            style: const TextStyle(color: Colors.black87),
                            dropdownColor: const Color(0xFF1A1F2E),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Select Days:',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: _dayOptions.asMap().entries.map((entry) {
                              final index = entry.key;
                              final day = entry.value;
                              final isSelected = selectedDays.contains(day);
                              return FilterChip(
                                label: Text(_dayNames[index]),
                                selected: isSelected,
                                onSelected: (bool selected) {
                                  setDialogState(() {
                                    if (selected) {
                                      selectedDays.add(day);
                                    } else {
                                      selectedDays.remove(day);
                                    }
                                  });
                                },
                                backgroundColor: Colors.white.withOpacity(0.1),
                                selectedColor: const Color(0xFF2196F3),
                                labelStyle: TextStyle(
                                  color: isSelected ? Colors.white : Colors.white70,
                                ),
                              );
                            }).toList(),
                          ),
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
                                onPressed: () {
                                  final title = titleController.text.trim();
                                  if (title.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Please enter a habit title'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                    return;
                                  }
                                  if (selectedDays.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Please select at least one day'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                    return;
                                  }
                                  
                                  setState(() {
                                    habit['title'] = title;
                                    habit['frequency'] = selectedFrequency;
                                    habit['days'] = selectedDays;
                                  });
                                  
                                  Navigator.of(context).pop();
                                  
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Habit "${title}" updated successfully!'),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2196F3),
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Save Changes'),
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
          },
        );
      },
    );
  }

  void _deleteHabit(Map habit) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final theme = Theme.of(context);
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(16),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Delete Habit',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Are you sure you want to delete "${habit['title']}"?\n\nThis action cannot be undone.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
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
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            final deletedHabit = Map<String, dynamic>.from(habit);
                            setState(() {
                              habits.removeWhere((h) => h == habit);
                            });
                            Navigator.of(context).pop();
                            
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Habit "${habit['title']}" deleted'),
                                backgroundColor: Colors.red,
                                action: SnackBarAction(
                                  label: 'Undo',
                                  textColor: Colors.white,
                                  onPressed: () {
                                    setState(() {
                                      habits.add(deletedHabit);
                                    });
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Habit "${habit['title']}" restored'),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            );
                          },
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _addAnotherHabit() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final titleController = TextEditingController();
        String selectedFrequency = 'Daily';
        List<String> selectedDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
        
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add New Habit'),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'Habit Title',
                        hintText: 'e.g., Read a book, Exercise, Meditate',
                        border: OutlineInputBorder(),
                      ),
                      controller: titleController,
                      autofocus: true,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Frequency',
                        border: OutlineInputBorder(),
                      ),
                      value: selectedFrequency,
                      items: _frequencyOptions.map((String frequency) {
                        return DropdownMenuItem<String>(
                          value: frequency,
                          child: Text(frequency),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setDialogState(() {
                          selectedFrequency = newValue!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Select Days:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: _dayOptions.asMap().entries.map((entry) {
                        final index = entry.key;
                        final day = entry.value;
                        final isSelected = selectedDays.contains(day);
                        return FilterChip(
                          label: Text(_dayNames[index]),
                          selected: isSelected,
                          onSelected: (bool selected) {
                            setDialogState(() {
                              if (selected) {
                                selectedDays.add(day);
                              } else {
                                selectedDays.remove(day);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final title = titleController.text.trim();
                    if (title.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter a habit title'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    if (selectedDays.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please select at least one day'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    
                    setState(() {
                      habits.add({
                        'title': title,
                        'frequency': selectedFrequency,
                        'days': selectedDays,
                        'completedToday': false,
                        'completedCount': 0,
                        'streak': 0,
                        'createdAt': DateTime.now().millisecondsSinceEpoch,
                      });
                    });
                    
                    Navigator.of(context).pop();
                    
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Habit "${title}" added successfully!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  child: const Text('Add Habit'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _saveHabitsAndNavigate() async {
    setState(() {
      _saving = true;
    });
    try {
      final user = AuthService.user;
      if (user != null) {
                  final userDoc = AuthService.userDoc;
        // Ensure each habit has all required metadata
        final List<Map<String, dynamic>> habitsWithMetadata = habits.map((h) {
          final habit = Map<String, dynamic>.from(h);
          if (!habit.containsKey('completedToday')) {
            habit['completedToday'] = false;
          }
          if (!habit.containsKey('completedCount')) {
            habit['completedCount'] = 0;
          }
          if (!habit.containsKey('createdAt')) {
            habit['createdAt'] = DateTime.now().millisecondsSinceEpoch;
          }
          return habit;
        }).toList();
        // Overwrite the 'habits' array field on the user document
        await userDoc.set({
          'habits': habitsWithMetadata,
        }, SetOptions(merge: true));
      }
      setState(() {
        _saving = false;
      });
      // Go to personality test before coach selection
      final coachType = await Navigator.pushNamed(context, '/personality_test');
      if (coachType != null && coachType is String) {
        Navigator.pushNamed(
          context,
          '/coach',
          arguments: {
            'goal': selectedGoal,
            'approaches': selectedApproaches,
            'timeline': selectedTimeline,
            'habits': habits,
            'coachType': coachType,
          },
        );
      }
    } catch (e) {
      setState(() {
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save habits: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
