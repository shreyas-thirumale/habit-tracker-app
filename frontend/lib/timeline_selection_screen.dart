import 'package:flutter/material.dart';
import 'base.dart';
import 'habit_plan_preview_screen.dart';

class TimelineSelectionScreen extends StatelessWidget {
  const TimelineSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 24),
          const Text(
            "What's your timeline?",
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          const Text(
            'Choose how long you want focus on this habit set.',
            style: TextStyle(fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: [
              _buildTimelineButton('2 Weeks'),
              _buildTimelineButton('1 Month'),
              _buildTimelineButton('3 Months'),
              _buildTimelineButton('Custom'),
            ],
          ),
          const SizedBox(height: 32),
          // Placeholder for the bird image
          const Icon(Icons.emoji_nature, size: 100, color: Colors.blueAccent),
          const SizedBox(height: 16),
          const Text(
            "You're doing great!",
            style: TextStyle(fontSize: 20, color: Colors.deepPurple, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurpleAccent,
                shape: StadiumBorder(),
                padding: const EdgeInsets.symmetric(vertical: 18),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HabitPlanPreviewScreen(),
                  ),
                );
              },
              child: const Text(
                'See My Plan',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildTimelineButton(String label) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        side: const BorderSide(color: Colors.grey),
      ),
      onPressed: () {},
      child: Text(
        label,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }
} 