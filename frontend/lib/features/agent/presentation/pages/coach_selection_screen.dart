import 'package:flutter/material.dart';
import 'package:frontend/base.dart';
import 'package:frontend/data/mock_data.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:frontend/providers/auth_provider.dart' as my_auth;
import 'package:frontend/features/agent/presentation/pages/agent_chat_screen.dart'; // Keep this import for navigation
import 'package:frontend/shared_components/continue_button.dart'; // Reused
import 'package:frontend/features/agent/presentation/widgets/coach_selection_header.dart'; // New import
import 'package:frontend/features/agent/presentation/widgets/coach_grid.dart'; // New import
import 'package:frontend/features/agent/presentation/widgets/custom_coach_input.dart'; // New import
import 'package:frontend/utils/app_styles.dart'; // Assuming AppStyles for button styling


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
    }
  }

  void _onCoachSelected(int id) {
    setState(() {
      _selectedCoachId = id;
    });
  }

  Future<void> _onContinuePressed() async {
    if (_selectedCoachId != null) {
      final selectedCoach = MockData.coaches.firstWhere(
        (c) => c['id'] == _selectedCoachId,
      );
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({
              'goal': journeyData['goal'],
              'approaches': journeyData['approaches'], // Store as list
              'timeline': journeyData['timeline'],
              'habits': journeyData['habits'],
              'coach': selectedCoach['name'],
              'coachType': journeyData['coachType'] ?? selectedCoach['name'],
              'onboardingComplete': true,
            });
        // Refresh onboarding state in provider
        final authProvider = Provider.of<my_auth.AuthProvider>(
          context,
          listen: false,
        );
        await authProvider.refreshOnboardingState();

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const AgentChatScreen(),
            settings: RouteSettings(
              arguments: {'coach': selectedCoach},
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              const Expanded(
                flex: 2,
                child: CoachSelectionHeader(
                  title: "Choose your coach",
                  subtitle: "Select a voice that motivates you best.",
                ),
              ),
              Expanded(
                flex: 4,
                child: CoachGrid(
                  coaches: MockData.coaches,
                  selectedCoachId: _selectedCoachId,
                  recommendedCoachId: _recommendedCoachId,
                  onCoachSelected: _onCoachSelected,
                ),
              ),
              Expanded(
                flex: 3,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const CustomCoachInput(),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ContinueButton(
                        label: "Continue with this coach",
                        onPressed: _selectedCoachId != null ? _onContinuePressed : null,
                        isEnabled: _selectedCoachId != null,
                        // Note: AppStyles.primaryButton needs to be adapted for ContinueButton
                        // style: AppStyles.primaryButton,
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
}
