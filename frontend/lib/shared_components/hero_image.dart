import 'package:flutter/material.dart';

class HeroImage extends StatelessWidget {
  final String imagePath;
  final double height;
  final double? width;
  final BoxFit fit;
  final EdgeInsets? margin;

  const HeroImage({
    super.key,
    required this.imagePath,
    required this.height,
    this.width,
    this.fit = BoxFit.contain,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      child: Image.asset(
        imagePath,
        height: height,
        width: width,
        fit: fit,
      ),
    );
  }
}
