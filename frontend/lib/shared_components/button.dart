import 'package:flutter/material.dart';
import 'package:frontend/base.dart';

class SharedButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final bool expanded;

  const SharedButton({
    super.key,
    required this.label,
    this.onPressed,
    this.outlined = false,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final button = outlined
        ? OutlinedButton(
            style: AppStyles.outlinedButton,
            onPressed: onPressed,
            child: Text(label, style: AppStyles.outlinedButtonText),
          )
        : ElevatedButton(
            style: AppStyles.primaryButton,
            onPressed: onPressed,
            child: Text(label, style: AppStyles.buttonText),
          );
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
