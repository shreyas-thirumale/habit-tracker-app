import 'package:flutter/material.dart';
import '../../../../base.dart';
import 'agent_chat_screen.dart';
import '../../../../data/mock_data.dart';
import 'package:frontend/features/habits/presentation/pages/habits.dart';
import 'coach_chat_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../../../providers/auth_provider.dart' as my_auth;

class CoachSelectionScreen extends StatefulWidget {
  const CoachSelectionScreen({super.key});

  @override
  State<CoachSelectionScreen> createState() => _CoachSelectionScreenState();
}

class _CoachSelectionScreenState extends State<CoachSelectionScreen> {
  int? _selectedCoachId;
  int? _recommendedCoachId;
  late Map<String, dynamic> journeyData;

  int? _coachIdForType(String? coachType) {
    if (coachType == null) return null;
    switch (coachType) {
      case 'David Goggins':
        return 1;
      case 'Soft Coach':
        return 2;
      case 'Carl Sagan':
        return 3;
      case 'Faith Coach':
        return 4;
      default:
        return null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      journeyData = Map<String, dynamic>.from(args);
      final coachType = journeyData['coachType'] as String?;
      _recommendedCoachId = _coachIdForType(coachType);
      if (_recommendedCoachId != null) {
        _selectedCoachId = _recommendedCoachId;
      }
    } else {
      journeyData = {};
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              // 1. Top Text Section
              Expanded(
                flex: 2,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Choose your coach",
                      textAlign: TextAlign.center,
                      style: theme.textTheme.displayLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Select a voice that motivates you best.",
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),

              // 2. Coach Options Grid
              Expanded(
                flex: 4,
                child: Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  alignment: WrapAlignment.center,
                  children: MockData.coaches.map((coach) {
                    return _buildCoachCard(
                      id: coach['id'],
                      name: coach['name'],
                      quote: coach['quote'],
                      icon: coach['icon'],
                      theme: theme,
                    );
                  }).toList(),
                ),
              ),

              // 3. Custom Entry & Continue Button
              Expanded(
                flex: 3,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextField(
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        hintText: 'Type your own',
                        hintStyle: TextStyle(color: Colors.grey.shade500),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _selectedCoachId != null
                            ? () async {
                                final selectedCoach = MockData.coaches
                                    .firstWhere(
                                      (c) => c['id'] == _selectedCoachId,
                                    );
                                final user = FirebaseAuth.instance.currentUser;
                                if (user != null) {
                                  final selectedCoach = MockData.coaches
                                      .firstWhere(
                                        (c) => c['id'] == _selectedCoachId,
                                      );
                                  await FirebaseFirestore.instance
                                      .collection('users')
                                      .doc(user.uid)
                                      .update({
                                        'goal': journeyData['goal'],
                                        'approach': journeyData['approach'],
                                        'timeline': journeyData['timeline'],
                                        'habits': journeyData['habits'],
                                        'coach': selectedCoach['name'],
                                        'coachType':
                                            journeyData['coachType'] ??
                                            selectedCoach['name'],
                                        'onboardingComplete': true,
                                      });
                                  // Refresh onboarding state in provider
                                  final authProvider =
                                      Provider.of<my_auth.AuthProvider>(
                                        context,
                                        listen: false,
                                      );
                                  await authProvider.refreshOnboardingState();

                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => AgentChatScreen(),
                                      settings: RouteSettings(
                                        arguments: {'coach': selectedCoach},
                                      ),
                                    ),
                                  );
                                }
                              }
                            : null,
                        style: AppStyles.primaryButton,
                        child: Text(
                          "Continue with this coach",
                          style: theme.textTheme.labelLarge,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCoachCard({
    required int id,
    required String name,
    required String quote,
    required IconData icon,
    required ThemeData theme,
  }) {
    final bool isSelected = _selectedCoachId == id;
    final bool isRecommended = _recommendedCoachId == id;
    final Color selectedColor = theme.colorScheme.primary;
    final Color unselectedColor = Colors.grey.shade300;

    return Stack(
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              _selectedCoachId = id;
            });
          },
          child: Container(
            width:
                (MediaQuery.of(context).size.width - 48 - 16) /
                2, // (Screen width - horizontal padding - spacing) / 2
            height: 150,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected
                  ? selectedColor.withOpacity(0.05)
                  : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? selectedColor : unselectedColor,
                width: isSelected ? 2.0 : 1.0,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: selectedColor.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : [],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 40, color: selectedColor),
                const SizedBox(height: 8),
                Text(
                  name,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: selectedColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  quote,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        if (isRecommended)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: selectedColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Recommended',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
