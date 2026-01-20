import 'dart:math';
import 'package:flutter/material.dart';
import 'package:frontend/data/mock_data.dart';
import 'package:frontend/base.dart';
import 'package:frontend/features/habits/service/habits_service.dart';
import 'package:frontend/shared_components/bottom_nav_bar.dart';
import 'package:frontend/shared_components/speech_bubble.dart';
import 'package:frontend/shared_components/shimmer_text.dart';
import 'package:frontend/features/companion/services/treats_service.dart';
import 'package:frontend/routes/routes.dart';
import 'package:frontend/ui/buttons/primary_button.dart';
import 'package:frontend/controller/navigation_controller.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:frontend/features/companion/presentation/pages/minigame_page.dart';
import 'package:frontend/services/achievements_service.dart';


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
  Map<String, Achievement> _achievements = {};

  final HabitService habitService = HabitService();
  late final String _frogMood;

  // "-1 treat" animation
  bool _showMinusOne = false;
  late final AnimationController _minusOneController;
  late final Animation<Offset> _minusOneOffset;

  // Companion feed animation
  late final AnimationController _companionController;
  late final Animation<double> _companionScale;
  
  // Sound player (for feeding animation)
  late final AudioPlayer _audioPlayer;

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

    // Companion mood
    final progressPct = habitService.getTodayProgress() * 100;
    if (progressPct >= 75) {
      _frogMood = 'assets/frog_happy.png';
    } else if (progressPct >= 50) {
      _frogMood = 'assets/frog_upset.png';
    } else {
      _frogMood = 'assets/frog_sad.png';
    }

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

    // Companion feed animation
    _companionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );
    _companionScale = TweenSequence([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.3)
            .chain(CurveTween(curve: Curves.bounceOut)),
        weight: 25,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.3, end: 1.0)
            .chain(CurveTween(curve: Curves.linear)),
        weight: 75,
      ),
    ]).animate(_companionController);

    // Init audio player
    _audioPlayer = AudioPlayer();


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
    _companionController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadUserStats() async {
    final treats = await treatService.getTreats() ?? 0;
    final totalXP = await treatService.getXP() ?? 0;
    final currentLevel = await treatService.getLevel() ?? 0;
    final achievements = await AchievementsService.loadAchievements();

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
      _achievements = achievements;
    });
  }

  int xpForNextLevel(int level) => 100 + 20 * level;

  List<Achievement> _getUnlockedAchievements() {
    return _achievements.values.where((achievement) => achievement.unlocked).toList();
  }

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

    // Trigger feed animation and sound
    if (!_companionController.isAnimating) {
      await _audioPlayer.play(AssetSource('sounds/ribbit.mp3'));
      _companionController.forward(from: 0);
    }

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
    if (index == 3) return; // Already on Friends
    NavigationController.goToTab(context, index);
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
      child: SingleChildScrollView(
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
                          duration: const Duration(seconds: 7),
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              if (_showMinusOne)
                Positioned(
                  left: 100,
                  top: 80,
                  child: SlideTransition(
                    position: _minusOneOffset,
                    child: FadeTransition(
                      opacity: _minusOneController,
                      child: Text(
                        '-1',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: const Color.fromARGB(255, 83, 52, 169),
                          fontWeight: FontWeight.w900,
                          fontSize: 25,
                        ),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 15),
                child: Center(
                  child: ScaleTransition(
                    scale: _companionScale,
                    child: Image.asset(
                        _frogMood,
                        height: 200,
                        fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 50,
                top: 150,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const MinigameScreen()),
                    );
                  },
                    child: const Text('Play Minigame'),
                ) 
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

          // Achievements/Badges Section
          if (_getUnlockedAchievements().isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.emoji_events,
                        color: Color(0xFF2196F3),
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Achievements',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF6D5DD3),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _getUnlockedAchievements().map((achievement) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF2196F3), Color(0xFF1A1F2E)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF2196F3).withOpacity(0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.emoji_events,
                              color: Colors.white,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                achievement.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],

          if (treatErrMessage != null)
            Text(
              treatErrMessage!,
              style: TextStyle(color: Colors.red, fontSize: 18),
            ),
          SizedBox(height: 6),
          // Feed Treat
          PrimaryButton(
            key: const Key('feed_treat_button'),
            label: 'Feed Treat',
            onPressed: _handleFeedTreat,
          ),
          const SizedBox(height: 16),

          // Pet button
          PrimaryButton(
            key: const Key('pet_button'),
            label: 'Pet',
            onPressed: _handlePet,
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
      ),
    );
  }
}
