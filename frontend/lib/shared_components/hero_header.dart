import 'package:flutter/material.dart';

class HeroHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final double titleSize;
  final double subtitleSize;
  final TextAlign textAlign;
  final Color titleColor;
  final Color? subtitleColor;

  const HeroHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.titleSize = 32,
    this.subtitleSize = 16,
    this.textAlign = TextAlign.center,
    this.titleColor = Colors.black,
    this.subtitleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          textAlign: textAlign,
          style: TextStyle(
            fontFamily: 'Bungee',
            fontSize: titleSize,
            color: titleColor,
            height: 1.2,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 32),
          Text(
            subtitle!,
            textAlign: textAlign,
            style: TextStyle(
              fontSize: subtitleSize,
              color: subtitleColor ?? Colors.grey[800],
            ),
          ),
        ],
      ],
    );
  }
}
