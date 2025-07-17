// base.dart
import 'package:flutter/material.dart';

class BaseScreen extends StatelessWidget {
  final Widget child;
  final String? title;
  final bool showAppBar;
  final Widget? bottomNav;
  final Widget? floatingCompanion;
  final VoidCallback? onBack;

  const BaseScreen({
    super.key,
    required this.child,
    this.title,
    this.showAppBar = false,
    this.bottomNav,
    this.floatingCompanion,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    // Use theme colors
    final theme = Theme.of(context);
    final backgroundColor = theme.colorScheme.background;
    final textColor = theme.textTheme.displayLarge?.color ?? const Color(0xFF3C3C3C);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: showAppBar && title != null
          ? AppBar(
              leading: onBack != null
                  ? IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: onBack,
                    )
                  : null,
              title: Text(
                title!,
                style: theme.textTheme.displayMedium?.copyWith(
                  color: textColor,
                ),
              ),
              backgroundColor: backgroundColor,
              elevation: 0,
              centerTitle: false,
              iconTheme: IconThemeData(color: textColor),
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
    backgroundColor: const Color(0xFF6D5DD3),
    foregroundColor: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    padding: const EdgeInsets.symmetric(vertical: 18),
    textStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
    ),
  );

  static final ButtonStyle outlinedButton = OutlinedButton.styleFrom(
    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    side: const BorderSide(color: Color(0xFF6D5DD3)),
    foregroundColor: const Color(0xFF6D5DD3),
  );

  static const TextStyle largeTitle = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: Color(0xFF3C3C3C),
  );

  static const TextStyle subtitle = TextStyle(
    fontSize: 16,
    color: Color(0xFF4F4F4F),
  );

  static const TextStyle motivational = TextStyle(
    fontSize: 20,
    color: Color(0xFF6D5DD3),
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
    color: Color(0xFF6D5DD3),
  );

  static const TextStyle dayBox = TextStyle(
    fontWeight: FontWeight.bold,
    color: Color(0xFF4F4F4F),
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
        color: const Color(0xFFF0F0F0),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF6D5DD3).withOpacity(0.3)),
      ),
      child: Text(label, style: AppStyles.dayBox),
    );
  }
}