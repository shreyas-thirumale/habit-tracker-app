import 'package:flutter/material.dart';
import '../shared_components/shared_components.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCF9F4),
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            const HeroHeader(
              title: 'Build habits\nthat last.',
              titleSize: 32,
            ),
            const SizedBox(height: 32),
            const HeroImage(
              imagePath: 'assets/frog.png',
              height: 200,
            ),
            const Spacer(),
            AuthButton(
              label: 'Get Started',
              onPressed: () => Navigator.pushNamed(context, '/login'),
              isExpanded: true,
            ),
          ],
        ),
      ),
    );
  }
} 