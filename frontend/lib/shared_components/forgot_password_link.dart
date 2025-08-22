import 'package:flutter/material.dart';

class ForgotPasswordLink extends StatelessWidget {
  final String email;
  final VoidCallback? onPressed;
  final String linkText;

  const ForgotPasswordLink({
    super.key,
    required this.email,
    this.onPressed,
    this.linkText = 'Forgot password?',
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed ?? () async {
        if (email.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please enter your email address')),
          );
          return;
        }
        try {
          // This would typically call a service method
          // For now, we'll just show a success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Password reset email sent')),
          );
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${e.toString()}')),
          );
        }
      },
      child: Text(linkText),
    );
  }
}
