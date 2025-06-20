// base.dart
import 'package:flutter/material.dart';

class BaseScreen extends StatelessWidget {
  final Widget child;
  final String? title;
  final bool showAppBar;
  final Widget? bottomNav;
  final Widget? floatingCompanion;

  const BaseScreen({
    super.key,
    required this.child,
    this.title,
    this.showAppBar = false,
    this.bottomNav,
    this.floatingCompanion,
  });

  @override
  Widget build(BuildContext context) {
    // Define custom colors
    const Color backgroundColor = Color(0xFFFCF8F3); // light cream
    const Color buttonColor = Color(0xFF9B8AFB); // soft purple
    const Color textColor = Color(0xFF222222); // dark text

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: showAppBar && title != null
          ? AppBar(
              title: Text(
                title!,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 28,
                  color: textColor,
                ),
              ),
              backgroundColor: backgroundColor,
              elevation: 0,
              centerTitle: false,
              iconTheme: const IconThemeData(color: textColor),
            )
          : null,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: child,
            ),
            if (floatingCompanion != null)
              Positioned(
                bottom: 80,
                right: 16,
                child: floatingCompanion!,
              ),
          ],
        ),
      ),
      bottomNavigationBar: bottomNav != null
          ? Container(
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.07),
                    blurRadius: 16,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: bottomNav,
            )
          : null,
    );
  }
}