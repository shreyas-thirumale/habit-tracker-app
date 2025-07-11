import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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



  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      bottomNavigationBar: _buildBottomNavBar(theme),
      body: FutureBuilder<Map<String, dynamic>>(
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
                    final now = DateTime.now();
                    final startOfDay = DateTime(now.year, now.month, now.day);
                    final endOfDay = startOfDay.add(const Duration(days: 1));
                    final existing = await checkinsRef
                        .where('habitTitle', isEqualTo: _habits[index]['title'])
                        .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
                        .where('timestamp', isLessThan: Timestamp.fromDate(endOfDay))
                        .get();
                    if (val == true) {
                      if (existing.docs.isEmpty) {
                        await checkinsRef.add({
                          'habitTitle': _habits[index]['title'],
                          'timestamp': FieldValue.serverTimestamp(),
                        });
                      }
                    } else if (val == false) {
                      for (var doc in existing.docs) {
                        await checkinsRef.doc(doc.id).delete();
                      }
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
