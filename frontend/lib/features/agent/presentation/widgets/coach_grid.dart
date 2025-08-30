import 'package:flutter/material.dart';
import 'package:frontend/data/mock_data.dart'; // Assuming MockData is still used for coaches
import 'package:frontend/features/agent/presentation/widgets/coach_card.dart';

class CoachGrid extends StatelessWidget {
  final List<Map<String, dynamic>> coaches;
  final int? selectedCoachId;
  final int? recommendedCoachId;
  final Function(int) onCoachSelected;

  const CoachGrid({
    super.key,
    required this.coaches,
    required this.selectedCoachId,
    required this.recommendedCoachId,
    required this.onCoachSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      alignment: WrapAlignment.center,
      children: coaches.map((coach) {
        return CoachCard(
          id: coach['id'],
          name: coach['name'],
          quote: coach['quote'],
          icon: coach['icon'],
          isSelected: selectedCoachId == coach['id'],
          isRecommended: recommendedCoachId == coach['id'],
          onTap: () => onCoachSelected(coach['id']),
        );
      }).toList(),
    );
  }
}
