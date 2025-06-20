import 'package:flutter/material.dart';
import 'base.dart';

class HabitPlanPreviewScreen extends StatelessWidget {
  const HabitPlanPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      showAppBar: false,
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
          const SizedBox(height: 24),
          _buildHabitCard(),
          const SizedBox(height: 12),
          _buildAddHabitRow(),
          const SizedBox(height: 24),
          const Text(
            'Looks great!\nReady to go?',
            style: AppStyles.motivational,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          // Placeholder for the bird image
          const Icon(Icons.emoji_nature, size: 100, color: Colors.blueAccent),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: AppStyles.primaryButton,
              onPressed: () {
                // TODO: Confirm plan action
              },
              child: const Text(
                'Confirm Plan',
                style: AppStyles.buttonText,
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildHabitCard() {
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
                const Text(
                  'Workout (Gym) - 3x/week',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () {},
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: const [
                DayBox('M'),
                DayBox('W'),
                DayBox('F'),
                SizedBox(width: 12),
                Text('Start with 30 min'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddHabitRow() {
    return Row(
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
    );
  }
} 