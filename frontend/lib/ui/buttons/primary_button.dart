/// Primary CTA button used across screens.
///
/// UI-only: accepts data via constructor and emits callbacks.
import 'package:flutter/material.dart';

/// A primary styled button with optional loading and leading icon.
class PrimaryButton extends StatelessWidget {
  /// Label text displayed on the button.
  final String label;

  /// Tap callback.
  final VoidCallback onPressed;

  /// Show a loading spinner, disables presses.
  final bool loading;

  /// Optional leading icon.
  final IconData? icon;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ElevatedButton(
      key: Key('primary_button_$label'),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      onPressed: loading ? null : onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (loading) ...[
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  theme.colorScheme.onPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ] else if (icon != null) ...[
            Icon(icon, size: 20),
            const SizedBox(width: 8),
          ],
          Text(label, style: theme.textTheme.labelLarge),
        ],
      ),
    );
  }
}


