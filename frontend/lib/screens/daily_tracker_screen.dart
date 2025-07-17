import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../base.dart';
import '../shared_components/bottom_nav_bar.dart';
import 'companion_screen.dart';
import 'progress_screen.dart';
import 'settings_screen.dart';
import 'agent_chat_screen.dart';

class DailyTrackerScreen extends StatefulWidget {
  const DailyTrackerScreen({super.key});

  @override
  State<DailyTrackerScreen> createState() => _DailyTrackerScreenState();
}

class _DailyTrackerScreenState extends State<DailyTrackerScreen> {
  late List<Map<String, dynamic>> _habits;
  late List<bool> _completed;
  bool _dataLoaded = false;
  int _selectedIndex = 0;

  Future<Map<String, dynamic>> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    final docRef = FirebaseFirestore.instance.collection('users').doc(user!.uid);
    final doc = await docRef.get();
    final data = doc.data()!;

    final String? lastCompleted = data['lastCompletedDate'];
    final today = DateTime.now();
    final habits = List<Map<String, dynamic>>.from(data['habits'] ?? []);

    bool needsReset = false;

    if (lastCompleted == null) {
      needsReset = true;
    } else {
      final lastDate = DateTime.parse(lastCompleted);
      needsReset = today.year != lastDate.year ||
          today.month != lastDate.month ||
          today.day != lastDate.day;
    }

    if (needsReset) {
      // Reset all checkboxes
      for (var habit in habits) {
        habit['completedToday'] = false;
      }

      // Save updated data back to Firestore
      await docRef.update({
        'habits': habits,
        'lastCompletedDate': today.toIso8601String(),
      });
    }

    // Return the updated data
    return {
      ...data,
      'habits': habits,
      'lastCompletedDate': today.toIso8601String(),
    };
  }

  void _onNavTap(int index) {
    if (index == _selectedIndex) return;
    setState(() {
      _selectedIndex = index;
    });
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/home');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/companion');
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/tracker');
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/settings');
        break;
      case 4:
        Navigator.pushReplacementNamed(context, '/chat');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BaseScreen(
      showAppBar: false,
      bottomNav: BottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _onNavTap,
      ),
      child: FutureBuilder<Map<String, dynamic>>(
        future: _loadUserData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData) {
            return const Center(child: Text('No user data found.'));
          }

          final userData = snapshot.data!;
          final name = userData['name'] ?? 'Friend';
          final List habits = userData['habits'] ?? [];
          if (!_dataLoaded) {
            _habits = List<Map<String, dynamic>>.from(habits);
            // Initialize completedCount if missing
            for (var habit in _habits) {
              if (!habit.containsKey('completedCount')) {
                habit['completedCount'] = 0;
              }
            }
            _completed = _habits.map<bool>((h) => h['completedToday'] == true).toList();
            _dataLoaded = true;
          }

          int remaining = _completed.where((c) => !c).length;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                children: [
                  _buildGreetingHeader(theme, name),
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
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGreetingHeader(ThemeData theme, String name) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'HI ${name.toUpperCase()} 👋',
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
                  setState(() {
                    _completed[index] = val!;
                    if (val == true && _habits[index]['completedToday'] != true) {
                      _habits[index]['completedCount'] = (_habits[index]['completedCount'] ?? 0) + 1;
                    } else if (val == false && _habits[index]['completedToday'] == true) {
                      if ((_habits[index]['completedCount'] ?? 0) > 0) {
                        _habits[index]['completedCount'] = (_habits[index]['completedCount'] ?? 1) - 1;
                      }
                    }
                    _habits[index]['completedToday'] = val;
                  });

                  final user = FirebaseAuth.instance.currentUser;
                  if (user != null) {
                    await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
                      'habits': _habits,
                      'lastCompletedDate': DateTime.now().toIso8601String(),
                    });

                    final checkinsRef = FirebaseFirestore.instance
                        .collection('users')
                        .doc(user.uid)
                        .collection('checkins');
                    await checkinsRef.add({
                      'habit': _habits[index]['title'],
                      'completed': val,
                      'timestamp': DateTime.now(),
                    });
                  }
                },
              ),
              Expanded(
                child: Text(
                  _habits[index]['title'] ?? '',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isSleepHabit ? Colors.deepPurple : Colors.black,
                  ),
                ),
              ),
              if (isSleepHabit)
                const Icon(Icons.nightlight_round, color: Colors.deepPurple),
            ],
          ),
          if (_habits[index]['completedCount'] != null)
            Padding(
              padding: const EdgeInsets.only(left: 8.0, top: 2.0),
              child: Text(
                'Completed: ${_habits[index]['completedCount']}x',
                style: theme.textTheme.bodyMedium,
              ),
            ),
        ],
      ),
    );
  }
}
