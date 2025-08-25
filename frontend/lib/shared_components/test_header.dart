import 'package:flutter/material.dart';

class TestHeader extends StatelessWidget {
  final String title;
  final String description;
  final double titleSize;
  final double descriptionSize;
  final Color titleColor;
  final Color? descriptionColor;

  const TestHeader({
    super.key,
    required this.title,
    required this.description,
    this.titleSize = 32,
    this.descriptionSize = 16,
    this.titleColor = Colors.black,
    this.descriptionColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.displayLarge?.copyWith(
            fontWeight: FontWeight.w900,
            fontSize: titleSize,
            color: titleColor,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          description,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontSize: descriptionSize,
            color: descriptionColor ?? Colors.grey[800],
          ),
        ),
      ],
    );
  }
}
