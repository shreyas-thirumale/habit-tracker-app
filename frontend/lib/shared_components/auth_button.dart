import 'package:flutter/material.dart';

class AuthButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isPrimary;
  final bool isExpanded;
  final Widget? icon;

  const AuthButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.isPrimary = true,
    this.isExpanded = true,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final button = ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: isPrimary ? const Color(0xFF2196F3) : (theme.brightness == Brightness.dark ? const Color(0xFF1A1F2E) : Colors.white),
        foregroundColor: isPrimary ? Colors.black : (theme.brightness == Brightness.dark ? Colors.white : Colors.black87),
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(32),
          side: isPrimary ? BorderSide.none : BorderSide(color: theme.brightness == Brightness.dark ? Colors.grey.shade800 : Colors.grey.shade300),
        ),
      ),
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: isPrimary ? Colors.black : (theme.brightness == Brightness.dark ? Colors.white : Colors.black87),
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  icon!,
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isPrimary ? Colors.black : (theme.brightness == Brightness.dark ? Colors.white : Colors.black87),
                  ),
                ),
              ],
            ),
    );

    return isExpanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
