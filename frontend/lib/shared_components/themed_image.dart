import 'package:flutter/material.dart';

class ThemedImage extends StatelessWidget {
  final String imagePath;
  final double height;
  final BoxFit fit;
  final IconData? placeholderIcon;
  final double? placeholderSize;

  const ThemedImage({
    super.key,
    required this.imagePath,
    required this.height,
    this.fit = BoxFit.contain,
    this.placeholderIcon,
    this.placeholderSize,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        imagePath,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: height,
            width: height, // Assuming square for placeholder
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              placeholderIcon ?? Icons.image_not_supported,
              size: placeholderSize ?? height * 0.5,
              color: Colors.grey,
            ),
          );
        },
      ),
    );
  }
}

