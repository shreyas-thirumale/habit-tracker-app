import 'dart:math';
import 'package:flutter/material.dart';
import 'package:frontend/data/mock_data.dart';
import 'package:frontend/services/treats_service.dart';
import '../base.dart';
import '../shared_components/bottom_nav_bar.dart';
import '../services/navigation_service.dart';
import '../routes/routes.dart';
import '../shared_components/speech_bubble.dart';
import '../shared_components/shimmer_text.dart';

class CompanionScreen extends StatefulWidget {
  const CompanionScreen({super.key});

  @override
  State<CompanionScreen> createState() => _CompanionScreenState();
}

class _CompanionScreenState extends State<CompanionScreen> {
  bool _showBubble = false;
  String _currentMessage = '';
  final TreatService treatService = TreatService();

  void _onBackToHome(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
  }

  void _onNavTap(BuildContext context, int index) {
    if (index == 1) return; // Already on Companion
    switch (index) {
      case 0:
        Nav.replace(context, Routes.home);
        break;
      case 2:
        Nav.replace(context, Routes.tracker);
        break;
      case 3:
        Nav.replace(context, Routes.friends);
        break;
      case 4:
        Nav.replace(context, Routes.settings);
        break;
      case 5:
        Nav.replace(context, Routes.chat);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final List<String> messages = MockData.motivations;
    String newMessage = messages[Random().nextInt(messages.length)];

    return BaseScreen(
      showAppBar: true,
      title: 'Your Companion',
      onBack: () => _onBackToHome(context),
      bottomNav: BottomNavBar(
        currentIndex: 1,
        onTap: (index) => _onNavTap(context, index),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 8),

          // Frog image with speech bubble
          Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                left: 50,
                child: FutureBuilder<int?>(
                  future: treatService.getTreats(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Text(
                        "Error: ${snapshot.error}",
                        style: theme.textTheme.titleLarge,
                      );
                    } else {
                      final treatAmount = snapshot.data ?? 0;
                      return Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Treats:\n\n', // label
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 27,
                                color: Color.fromRGBO(109, 93, 211, 1),
                              ),
                            ),
                            WidgetSpan(
                              child: ShimmerText(
                                text: '🍪 $treatAmount',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                ),
                                duration: const Duration(seconds: 3),
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      );
                    }
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(top: 15),
                child: Center(
                  child: Image.asset(
                    'assets/frog.png',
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
                          Icons.pets,
                          size: 60,
                          color: Colors.grey,
                        ),
                      );
                    },
                  ),
                ),
              ),

              if (_showBubble)
                Positioned(
                  top: 1,
                  left: MediaQuery.of(context).size.width / 2 + 65,
                  child: SpeechBubble(
                    child: Text(
                      _currentMessage,
                      style: TextStyle(color: Colors.white),
                      softWrap: true,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 24),

          Text(
            'Level 2  b7 35 / 100 XP',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),

          LinearProgressIndicator(
            value: 35 / 100,
            backgroundColor: Colors.grey.shade200,
            color: theme.colorScheme.primary,
            minHeight: 10,
            borderRadius: BorderRadius.circular(8),
          ),

          const SizedBox(height: 24),

          Opacity(
            opacity: 0.3,
            child: Column(
              children: [
                Icon(Icons.pets, size: 60),
                const SizedBox(height: 4),
                Text('Next Evolution', style: theme.textTheme.titleMedium),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Feed Treat button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
                elevation: 0,
              ),
              child: const Text('Feed Treat'),
            ),
          ),

          const SizedBox(height: 16),

          // Pet button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  _showBubble = true;
                  while (_currentMessage == newMessage) {
                    newMessage = messages[Random().nextInt(messages.length)];
                  }
                  _currentMessage = newMessage;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
                elevation: 0,
              ),
              child: const Text('Pet'),
            ),
          ),

          const SizedBox(height: 24),

          Text(
            'Stay consistent to help your companion evolve!',
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 16),

          GestureDetector(
            onTap: () => _onBackToHome(context),
            child: Text(
              'Back to Home',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
