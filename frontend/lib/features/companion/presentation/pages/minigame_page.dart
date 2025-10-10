import 'package:flutter/material.dart';
import 'package:frontend/shared_components/loading_indicator_screen.dart';

class MinigameScreen extends StatefulWidget {
  const MinigameScreen({super.key});

  @override
  State<MinigameScreen> createState() => _MinigameScreenState();
}

class _MinigameScreenState extends State<MinigameScreen> {
  bool _loading = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const LoadingIndicatorScreen();
    }
    
    return Text(
      'A future minigame will go here',
      textAlign: TextAlign.center,
    );
  }
}
