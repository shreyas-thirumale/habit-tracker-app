import 'dart:math';
import 'package:flutter/material.dart';
import 'package:frontend/data/mock_data.dart';
import 'package:frontend/features/companion/services/treats_service.dart';
import '../../../../base.dart';
import '../../../../shared_components/bottom_nav_bar.dart';
import '../../../../services/navigation_service.dart';
import '../../../../routes/routes.dart';
import '../../../../shared_components/speech_bubble.dart';
import '../../../../shared_components/shimmer_text.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:frontend/data/mock_data.dart';
import 'package:frontend/features/companion/services/treats_service.dart';
import '../../../../base.dart';
import '../../../../shared_components/bottom_nav_bar.dart';
import '../../../../services/navigation_service.dart';
import '../../../../routes/routes.dart';
import '../../../../shared_components/speech_bubble.dart';
import '../../../../shared_components/shimmer_text.dart';

class CompanionScreen extends StatefulWidget {
  const CompanionScreen({super.key});

  @override
  State<CompanionScreen> createState() => _CompanionScreenState();
}

class _CompanionScreenState extends State<CompanionScreen>
    with TickerProviderStateMixin {
  final TreatService treatService = TreatService();

  bool _showBubble = false;
  String _currentMessage = '';
  String? errMessage;
  String? treatErrMessage;

  int _currentTreats = 0;
  int _currentXP = 0;
  int _currentLevel = 0;

  // "-1 treat" animation
  bool _showMinusOne = false;
  late final AnimationController _minusOneController;
  late final Animation<Offset> _minusOneOffset;

  // Level-up animation
  late final AnimationController _levelUpController;
  late final Animation<double> _levelUpScale;

  late final AnimationController _xpController;
  late Animation<double> _xpAnimation;
  int _displayedXP = 0;

  @override
  void initState() {
    super.initState();
    _loadUserStats();

    // Treat "-1" animation
    _minusOneController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _minusOneOffset = Tween<Offset>(begin: Offset(0, 0), end: Offset(0, -1.5))
        .animate(
          CurvedAnimation(parent: _minusOneController, curve: Curves.easeOut),
        );
    _minusOneController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _minusOneController.reset();
        setState(() => _showMinusOne = false);
      }
    });

    // Level-up pop animation
    _levelUpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _levelUpScale = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(parent: _levelUpController, curve: Curves.easeOut),
    );
    _levelUpController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _levelUpController.reverse();
      }
    });

    _xpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _xpController.addListener(() {
      setState(() {
        _displayedXP = _xpAnimation.value.toInt();
      });
    });
  }

  @override
  void dispose() {
    _minusOneController.dispose();
    _levelUpController.dispose();
    _xpController.dispose();
    super.dispose();
  }

  Future<void> _loadUserStats() async {
    final treats = await treatService.getTreats() ?? 0;
    final totalXP = await treatService.getXP() ?? 0;
    final currentLevel = await treatService.getLevel() ?? 0;

    // Compute XP required for all previous levels
    int xpForPrevLevels = 0;
    for (int l = 0; l < currentLevel; l++) {
      xpForPrevLevels += xpForNextLevel(l);
    }

    // XP relative to current level
    int remainingXP = totalXP - xpForPrevLevels;
    if (remainingXP < 0) remainingXP = 0;

    // Animate XP bar
    _xpAnimation = Tween<double>(
      begin: 0,
      end: remainingXP.toDouble(),
    ).animate(CurvedAnimation(parent: _xpController, curve: Curves.easeOut));

    _xpController.forward(from: 0);

    setState(() {
      _currentTreats = treats;
      _currentXP = remainingXP;
      _currentLevel = currentLevel;
    });
  }

  int xpForNextLevel(int level) => 100 + 20 * level;

  void _handleFeedTreat() async {
    if (_currentTreats <= 0) {
      setState(() => treatErrMessage = "Insufficient treats!");
      return;
    }

    await treatService.incrementTreats(-1);
    await treatService.incrementXP(10);

    int newXP = _currentXP + 10;
    int newLevel = _currentLevel;

    if (newXP >= xpForNextLevel(_currentLevel)) {
      newXP -= xpForNextLevel(_currentLevel);
      newLevel += 1;
      await treatService.setLevel(newLevel);
      _levelUpController.forward();
    }

    // Animate XP bar
    _xpAnimation = Tween<double>(
      begin: _displayedXP.toDouble(), // start from current displayed XP
      end: newXP.toDouble(), // animate to new XP
    ).animate(CurvedAnimation(parent: _xpController, curve: Curves.easeOut));

    _xpController.forward(from: 0); // trigger the animation

    setState(() {
      _currentTreats -= 1;
      _currentXP = newXP;
      _currentLevel = newLevel;
      _showMinusOne = true;
      errMessage = null;
    });

    _minusOneController.forward();
  }

  void _handlePet() {
    final messages = MockData.motivations;
    String newMessage = messages[Random().nextInt(messages.length)];
    setState(() {
      _showBubble = true;
      while (_currentMessage == newMessage) {
        newMessage = messages[Random().nextInt(messages.length)];
      }
      _currentMessage = newMessage;
    });
  }

  void _onBackToHome(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
  }

  void _onNavTap(BuildContext context, int index) {
    if (index == 1) return;
    switch (index) {
      case 0:
        Nav.replace(context, Routes.home);
        break;
      case 2:
        Nav.replace(context, Routes.tracker);
        break;
      case 3:
        Nav.replace(context, Routes.friends);
        break;
      case 4:
        Nav.replace(context, Routes.settings);
        break;
      case 5:
        Nav.replace(context, Routes.chat);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final xpNext = xpForNextLevel(_currentLevel);

    final List<String> messages = MockData.motivations;
    String newMessage = messages[Random().nextInt(messages.length)];

    return BaseScreen(
      showAppBar: true,
      title: 'Your Companion',
      onBack: () => _onBackToHome(context),
      bottomNav: BottomNavBar(
        currentIndex: 1,
        onTap: (index) => _onNavTap(context, index),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 8),

          // Frog image + speech bubble + treats
          Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                left: 50,
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Treats:\n\n',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 27,
                          color: Color.fromRGBO(109, 93, 211, 1),
                        ),
                      ),
                      WidgetSpan(
                        child: ShimmerText(
                          text: '🍪 $_currentTreats',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                          ),
                          duration: const Duration(seconds: 3),
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              if (_showMinusOne)
                Positioned(
                  left: 90,
                  top: 50,
                  child: SlideTransition(
                    position: _minusOneOffset,
                    child: FadeTransition(
                      opacity: _minusOneController,
                      child: Text(
                        '-1',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 15),
                child: Center(
                  child: Image.asset(
                    'assets/frog.png',
                    height: 120,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              if (_showBubble)
                Positioned(
                  top: 1,
                  left: MediaQuery.of(context).size.width / 2 + 65,
                  child: SpeechBubble(
                    child: Text(
                      _currentMessage,
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                      softWrap: true,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 24),

          // Level + XP + Animated bar
          AnimatedBuilder(
            animation: _levelUpController,
            builder: (context, child) {
              return Transform.scale(
                scale: _levelUpScale.value,
                child: Column(
                  children: [
                    Text(
                      'Level $_currentLevel',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$_displayedXP / $xpNext XP',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: (_displayedXP / xpNext).clamp(0.0, 1.0),
                      backgroundColor: Colors.grey.shade200,
                      color: theme.colorScheme.primary,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),

          const SizedBox(height: 24),

          // Next Evolution / Paw
          Opacity(
            opacity: 0.3,
            child: Column(
              children: [
                const Icon(Icons.pets, size: 60),
                const SizedBox(height: 4),
                Text('Next Evolution', style: theme.textTheme.titleMedium),
              ],
            ),
          ),

          const SizedBox(height: 24),

          if (treatErrMessage != null)
            Text(
              treatErrMessage!,
              style: TextStyle(color: Colors.red, fontSize: 18),
            ),
          SizedBox(height: 6),
          // Feed Treat
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _handleFeedTreat,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
                elevation: 0,
              ),
              child: const Text('Feed Treat'),
            ),
          ),
          const SizedBox(height: 16),

          // Pet button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _handlePet,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
                elevation: 0,
              ),
              child: const Text('Pet'),
            ),
          ),

          const SizedBox(height: 24),

          Text(
            'Stay consistent to help your companion evolve!',
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 16),

          GestureDetector(
            onTap: () => _onBackToHome(context),
            child: Text(
              'Back to Home',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
