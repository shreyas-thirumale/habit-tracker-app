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

class AppStyles {
  static final ButtonStyle primaryButton = ElevatedButton.styleFrom(
    backgroundColor: Colors.deepPurpleAccent,
    foregroundColor: Colors.white,
    shape: const StadiumBorder(),
    padding: const EdgeInsets.symmetric(vertical: 18),
  );

  static final ButtonStyle outlinedButton = OutlinedButton.styleFrom(
    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    side: const BorderSide(color: Colors.grey),
  );

  static const TextStyle largeTitle = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    fontFamily: 'Georgia',
  );

  static const TextStyle subtitle = TextStyle(
    fontSize: 16,
  );

  static const TextStyle motivational = TextStyle(
    fontSize: 20,
    color: Colors.deepPurple,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle buttonText = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  static const TextStyle outlinedButtonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.black,
  );

  static const TextStyle dayBox = TextStyle(
    fontWeight: FontWeight.bold,
  );
}

class TimelineButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const TimelineButton(this.label, {this.onPressed, super.key});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: AppStyles.outlinedButton,
      onPressed: onPressed,
      child: Text(label, style: AppStyles.outlinedButtonText),
    );
  }
}

class DayBox extends StatelessWidget {
  final String label;
  const DayBox(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: AppStyles.dayBox),
    );
  }
}