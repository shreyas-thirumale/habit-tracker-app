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
    return Scaffold(
      appBar: showAppBar && title != null
          ? AppBar(title: Text(title!))
          : null,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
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
      bottomNavigationBar: bottomNav,
    );
  }
}