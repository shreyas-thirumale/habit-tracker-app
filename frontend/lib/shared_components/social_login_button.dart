import 'package:flutter/material.dart';

class SocialLoginButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final String assetPath;
  final double iconSize;

  const SocialLoginButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    required this.assetPath,
    this.iconSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: theme.brightness == Brightness.dark
            ? const Color(0xFF1A1F2E)
            : Colors.white,
        foregroundColor: theme.brightness == Brightness.dark
            ? Colors.white
            : Colors.black87,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(32),
          side: BorderSide(
            color: theme.brightness == Brightness.dark
                ? Colors.white
                : Colors.white,
          ),
        ),
      ),
      onPressed: isLoading ? null : onPressed,
      icon: isLoading
          ? SizedBox(
              width: iconSize,
              height: iconSize,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Image.asset(
              assetPath,
              height: iconSize,
              width: iconSize,
            ),
      label: isLoading
          ? const Text('Signing in...')
          : Text(label),
    );
  }
}
