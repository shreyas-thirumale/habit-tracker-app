/// Lightweight wrapper around Scaffold to standardize layout.
///
/// This is a UI-only helper; it does not own routing, state, or business logic.
import 'package:flutter/material.dart';

/// A minimal scaffold wrapper with common slots.
class AppScaffold extends StatelessWidget {
  /// The page body.
  final Widget body;

  /// Optional app bar to render.
  final PreferredSizeWidget? appBar;

  /// Optional floating action button.
  final Widget? floatingActionButton;

  /// Optional persistent bottom widget.
  final Widget? bottom;

  /// Optional background color; defaults to theme scaffold background.
  final Color? backgroundColor;

  const AppScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.bottom,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
      appBar: appBar,
      body: body,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottom,
    );
  }
}


