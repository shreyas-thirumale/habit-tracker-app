import 'package:flutter/material.dart';
import 'base.dart';
import 'habit_plan_preview_screen.dart';

class TimelineSelectionScreen extends StatelessWidget {
  const TimelineSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      showAppBar: false,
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
            children: [
              TimelineButton('2 Weeks', onPressed: () {}),
              TimelineButton('1 Month', onPressed: () {}),
              TimelineButton('3 Months', onPressed: () {}),
              TimelineButton('Custom', onPressed: () {}),
            ],
          ),
          const SizedBox(height: 32),
          Image.asset('assets/timelineavatar.png', height: 400),
          const SizedBox(height: 8),
          const Text(
            "You're doing great!",
            style: AppStyles.motivational,
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: AppStyles.primaryButton.copyWith(
                foregroundColor: MaterialStateProperty.all(Colors.black),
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
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
} 