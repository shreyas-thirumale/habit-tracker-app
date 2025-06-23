import 'package:flutter/material.dart';
import '../base.dart';
import '../data/mock_data.dart';
import 'habit_plan_preview_screen.dart';

class TimelineSelectionScreen extends StatefulWidget {
  const TimelineSelectionScreen({super.key});

  @override
  State<TimelineSelectionScreen> createState() => _TimelineSelectionScreenState();
}

class _TimelineSelectionScreenState extends State<TimelineSelectionScreen> {
  String? selectedTimeline;
  late String selectedGoal;
  late String selectedApproach;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      selectedGoal = args['goal'] as String;
      selectedApproach = args['approach'] as String;
    }
  }

  @override
  Widget build(BuildContext context) {
    final timelines = MockData.timelines;
    return BaseScreen(
      showAppBar: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 24),
            const Text(
              "What's your timeline?",
              style: AppStyles.largeTitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Choose how long you want focus on this habit set.',
              style: AppStyles.subtitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              alignment: WrapAlignment.center,
              children: timelines.map((timeline) => _buildTimelineButton(timeline)).toList(),
            ),
            const SizedBox(height: 32),
            Image.asset('assets/timelineavatar.png', height: 200),
            const SizedBox(height: 8),
            const Text(
              "You're doing great!",
              style: AppStyles.motivational,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: AppStyles.primaryButton.copyWith(
                  foregroundColor: MaterialStateProperty.all(Colors.black),
                ),
                onPressed: selectedTimeline != null
                    ? () {
                        Navigator.pushNamed(
                          context,
                          '/habit_plan_preview',
                          arguments: {
                            'goal': selectedGoal,
                            'approach': selectedApproach,
                            'timeline': selectedTimeline,
                          },
                        );
                      }
                    : null,
                child: const Text(
                  'See My Plan',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineButton(String timeline) {
    final bool selected = selectedTimeline == timeline;
    return ChoiceChip(
      label: Text(timeline, style: TextStyle(fontWeight: FontWeight.w600, color: selected ? Colors.white : Colors.black)),
      selected: selected,
      selectedColor: Colors.deepPurpleAccent,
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