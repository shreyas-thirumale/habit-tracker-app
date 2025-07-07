import 'package:flutter/material.dart';
import '../base.dart';
import 'companion_screen.dart';
import 'progress_screen.dart';
import 'settings_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DailyTrackerScreen extends StatefulWidget {
  const DailyTrackerScreen({super.key});

  @override
  State<DailyTrackerScreen> createState() => _DailyTrackerScreenState();
}

class _DailyTrackerScreenState extends State<DailyTrackerScreen> {
  late List<Map<String, dynamic>> _habits;
  late List<bool> _completed;
  int _selectedIndex = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final List? passedHabits = args?['habits'] as List?;
    final defaultHabits = [
      {'title': 'Go for a walk', 'subtitle': '10:00 AM'},
      {'title': 'Drink water', 'subtitle': 'x 2 times a day'},
      {'title': 'Read', 'subtitle': 'After dinner'},
      {'title': 'Sleep by midnight', 'subtitle': ''},
    ];
    if (passedHabits == null || passedHabits.isEmpty) {
      _habits = List<Map<String, dynamic>>.from(defaultHabits);
    } else {
      _habits = List<Map<String, dynamic>>.from(passedHabits);
    }
    _completed = List<bool>.filled(_habits.length, false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    int remaining = _completed.where((c) => !c).length;

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      bottomNavigationBar: _buildBottomNavBar(theme),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            children: [
              _buildGreetingHeader(theme),
              const SizedBox(height: 24),
              Text(
                remaining == 0
                    ? "You're all done today! 🎉"
                    : "Only $remaining left today!",
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    ...List.generate(_habits.length, (index) {
                      return _buildHabitCard(index, theme);
                    }),
                    const SizedBox(height: 80), // Extra space for nav bar
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGreetingHeader(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'HI ANUSHKA 👋',
          style: theme.textTheme.displayMedium,
        ),
        Image.asset(
          'assets/frog.png',
          height: 60,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(Icons.sentiment_very_satisfied, size: 60, color: Colors.grey);
          },
        ),
      ],
    );
  }

  Widget _buildHabitCard(int index, ThemeData theme) {
    bool isSleepHabit = _habits[index]['title'].toString().toLowerCase().contains('sleep');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4F2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Checkbox(
                value: _completed[index],
                onChanged: (val) async {
                  setState(() => _completed[index] = val!);
                  if (val == true) {
                    final user = FirebaseAuth.instance.currentUser;
                    if (user != null) {
                      await FirebaseFirestore.instance
                        .collection('users')
                        .doc(user.uid)
                        .collection('checkins')
                        .add({
                          'habit': _habits[index]['title'],
                          'timestamp': FieldValue.serverTimestamp(),
                        });
                    }
                  }
                },
                shape: const CircleBorder(),
                checkColor: Colors.white,
                activeColor: isSleepHabit ? theme.colorScheme.primary : const Color(0xFF63C469),
                side: BorderSide(color: Colors.grey.shade400, width: 2),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _habits[index]['title'] ?? '',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if ((_habits[index]['subtitle'] ?? '').isNotEmpty)
                    Text(
                      _habits[index]['subtitle'] ?? '',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                      ),
                    ),
                ],
              )
            ],
          ),
          if (isSleepHabit)
            Padding(
              padding: const EdgeInsets.only(left: 52, right: 16, bottom: 8),
              child: LinearProgressIndicator(
                value: 0.75,
                backgroundColor: Colors.grey.shade300,
                color: theme.colorScheme.primary,
                minHeight: 5,
                borderRadius: BorderRadius.circular(5),
              ),
            )
        ],
      ),
    );
  }

  Widget _buildBottomNavBar(ThemeData theme) {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      backgroundColor: Colors.white,
      selectedItemColor: theme.colorScheme.primary,
      unselectedItemColor: Colors.grey.shade400,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        if (index == 1) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CompanionScreen()),
          );
        } else if (index == 2) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ProgressScreen()),
          );
        } else if (index == 3) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SettingsScreen()),
          );
        } else {
          setState(() {
            _selectedIndex = index;
          });
        }
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.favorite),
          label: 'Companion',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bar_chart_rounded),
          label: 'Tracker',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: 'Profile',
        ),
      ],
    );
  }
} 