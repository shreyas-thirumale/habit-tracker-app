import 'package:flutter/material.dart';

class AuthFooter extends StatelessWidget {
  final String questionText;
  final String actionText;
  final VoidCallback onActionPressed;
  final String? frogImagePath;
  final double frogImageHeight;

  const AuthFooter({
    super.key,
    required this.questionText,
    required this.actionText,
    required this.onActionPressed,
    this.frogImagePath = 'assets/frog_happy.png',
    this.frogImageHeight = 50,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Center(child: Text("Don't have an account?")),
        Center(
          child: TextButton(
            onPressed: onActionPressed,
            child: Text(
              actionText,
              style: const TextStyle(color: Color(0xFF7A63E3)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (frogImagePath != null)
          Image.asset(frogImagePath!, height: frogImageHeight),
      ],
    );
  }
}
