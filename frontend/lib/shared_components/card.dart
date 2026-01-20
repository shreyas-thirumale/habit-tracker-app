import 'package:flutter/material.dart';

class SharedCard extends StatelessWidget {
  final IconData? icon;
  final String label;
  final String value;
  final bool highlight;
  final Widget? child;
  final EdgeInsetsGeometry? padding;

  const SharedCard({
    super.key,
    this.icon,
    required this.label,
    required this.value,
    this.highlight = false,
    this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: padding ?? const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark
            ? const Color(0xFF1A1F2E)
            : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
        color: Colors.white,
          width: 2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null)
            Icon(icon, color: highlight ? Colors.blue : Colors.grey, size: 28),
          if (icon != null) const SizedBox(height: 6),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.displayMedium?.copyWith(
              fontWeight: FontWeight.w900,
              color: theme.brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
          if (child != null) child!,
        ],
      ),
    );
  }
} 