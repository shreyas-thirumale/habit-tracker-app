import 'package:flutter/material.dart';
import 'package:frontend/base.dart';
import 'package:frontend/data/mock_data.dart';

import 'package:flutter/services.dart';

class TimelineSelectionScreen extends StatefulWidget {
  const TimelineSelectionScreen({super.key});

  @override
  State<TimelineSelectionScreen> createState() =>
      _TimelineSelectionScreenState();
}

class _TimelineSelectionScreenState extends State<TimelineSelectionScreen> {
  String? selectedTimeline;
  String selectedGoal = '';
  List<String> selectedApproaches = []; // Changed to List for multiple approaches
  String customSelectedUnit = 'Weeks';
  String? customInputValue = '1';
  String? errorText;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      selectedGoal = args['goal'] as String? ?? '';
      // Handle both single approach (backward compatibility) and multiple approaches
      if (args['approaches'] != null) {
        selectedApproaches = List<String>.from(args['approaches']);
      } else if (args['approach'] != null) {
        selectedApproaches = [args['approach'] as String];
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timelines = MockData.timelines;
    return BaseScreen(
      showAppBar: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 24),
            Text(
              "What's your timeline?",
              style: AppStyles.largeTitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Choose how long you want focus on this habit set.',
              style: AppStyles.subtitle,
              textAlign: TextAlign.center,
            ),
            // Display selected approaches
            if (selectedApproaches.isNotEmpty) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.colorScheme.primary.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'Selected Approaches:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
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
                            color: theme.colorScheme.primary,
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
            const SizedBox(height: 32),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              alignment: WrapAlignment.center,
              children: timelines
                  .map((timeline) => _buildTimelineButton(timeline, theme))
                  .toList(),
            ),
            const SizedBox(height: 10),

            if (selectedTimeline == 'Custom')
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 200,
                      child: TextField(
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          labelText: "Number of $customSelectedUnit",
                          border: OutlineInputBorder(),
                          hintText: '1',
                          errorText: errorText,
                        ),
                        onChanged: (value) {
                          customInputValue = value;
                        },
                      ),
                    ),

                    SizedBox(width: 10),

                    SizedBox(
                      width: 120,
                      child: DropdownButtonFormField<String>(
                        value: customSelectedUnit,
                        items: ['Weeks', 'Months'].map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            customSelectedUnit = newValue!;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 32),
            // Timeline avatar
            Center(
              child: Image.asset(
                'assets/timelineavatar.png',
                height: 120,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 120,
                    width: 120,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.schedule,
                      size: 80,
                      color: Colors.grey,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "You're doing great!",
              style: AppStyles.motivational,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: AppStyles.primaryButton,
                onPressed:
                    selectedTimeline != null && selectedTimeline!.isNotEmpty
                    ? () {
                        if (selectedTimeline == 'Custom') {
                          try {
                            int number = int.parse(customInputValue ?? '');
                            if (number < 1) {
                              setState(() {
                                errorText = "Minimum of 1 week";
                              });
                              return;
                            } else if (number > 100) {
                              setState(() {
                                errorText = "Selected timeline is too long";
                              });
                              return;
                            } else {
                              setState(() {
                                selectedTimeline =
                                    '$number $customSelectedUnit';
                                errorText = null;
                              });
                            }
                          } catch (e) {
                            setState(() {
                              errorText = "Please enter a valid number";
                            });
                            return;
                          }
                        }

                        Navigator.pushNamed(
                          context,
                          '/habit_plan_preview',
                          arguments: {
                            'goal': selectedGoal,
                            'approaches': selectedApproaches, // Pass as list
                            'timeline': selectedTimeline,
                          },
                        );
                      }
                    : null,
                child: Text('See My Plan', style: theme.textTheme.labelLarge),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineButton(String timeline, ThemeData theme) {
    final bool selected = selectedTimeline == timeline;
    return ChoiceChip(
      label: Text(
        timeline,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: selected
              ? Colors.white
              : theme.textTheme.bodyLarge?.color ?? Colors.black,
        ),
      ),
      selected: selected,
      selectedColor: theme.colorScheme.primary,
      backgroundColor: Colors.grey.shade200,
      onSelected: (_) {
        setState(() {
          selectedTimeline = timeline;
        });
      },
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      labelStyle: const TextStyle(fontSize: 16),
    );
  }
}
