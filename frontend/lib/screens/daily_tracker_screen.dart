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
  String? _errorMessage;
  bool _isLoading = true;
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        setState(() {
          _errorMessage = 'User not authenticated. Please log in again.';
          _isLoading = false;
        });
        return;
      }

      print('Current user: ${user.uid}');
      
      final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
      final doc = await docRef.get();
      
      if (!doc.exists) {
        setState(() {
          _errorMessage = 'User data not found. Please complete onboarding.';
          _isLoading = false;
        });
        return;
      }

      final data = doc.data()!;
      print('Firestore doc exists: ${doc.exists}');
      print('Firestore user doc: $data');

      final String? lastCompleted = data['lastCompletedDate'];
      final today = DateTime.now();
      final habits = List<Map<String, dynamic>>.from(data['habits'] ?? []);

      bool needsReset = false;

      if (lastCompleted == null) {
        needsReset = true;
      } else {
        try {
          final lastDate = DateTime.parse(lastCompleted);
          needsReset = today.year != lastDate.year ||
              today.month != lastDate.month ||
              today.day != lastDate.day;
        } catch (e) {
          print('Error parsing lastCompletedDate: $e');
          needsReset = true;
        }
      }

      if (needsReset) {
        // Reset all checkboxes
        for (var habit in habits) {
          habit['completedToday'] = false;
        }

        // Save updated data back to Firestore
        try {
          await docRef.update({
            'habits': habits,
            'lastCompletedDate': today.toIso8601String(),
          });
        } catch (e) {
          print('Error updating Firestore: $e');
          // Continue with local data even if update fails
        }
      }

      // Initialize the data
      _habits = List<Map<String, dynamic>>.from(habits);
      // Initialize completedCount if missing
      for (var habit in _habits) {
        if (!habit.containsKey('completedCount')) {
          habit['completedCount'] = 0;
        }
      }
      _completed = _habits.map<bool>((h) => h['completedToday'] == true).toList();
      _dataLoaded = true;

      setState(() {
        _userData = {
          ...data,
          'habits': habits,
          'lastCompletedDate': today.toIso8601String(),
        };
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading user data: $e');
      setState(() {
        _errorMessage = 'Failed to load data. Please check your connection and try again.';
        _isLoading = false;
      });
    }
  }

  Future<void> _updateHabitStatus(int index, bool value) async {
    try {
      setState(() {
        _completed[index] = value;
        if (value == true && _habits[index]['completedToday'] != true) {
          _habits[index]['completedCount'] = (_habits[index]['completedCount'] ?? 0) + 1;
        } else if (value == false && _habits[index]['completedToday'] == true) {
          if ((_habits[index]['completedCount'] ?? 0) > 0) {
            _habits[index]['completedCount'] = (_habits[index]['completedCount'] ?? 1) - 1;
          }
        }
        _habits[index]['completedToday'] = value;
      });

      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        try {
          await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
            'habits': _habits,
            'lastCompletedDate': DateTime.now().toIso8601String(),
          });

          // Try to add checkin record
          try {
            final checkinsRef = FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .collection('checkins');
            await checkinsRef.add({
              'habit': _habits[index]['title'],
              'completed': value,
              'timestamp': DateTime.now(),
            });
          } catch (e) {
            print('Error adding checkin record: $e');
            // Continue even if checkin fails
          }
        } catch (e) {
          print('Error updating Firestore: $e');
          // Show a snackbar to inform user but don't block the UI
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Habit updated locally. Sync will retry later.'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        }
      }
    } catch (e) {
      print('Error updating habit status: $e');
      // Revert the change if there was an error
      setState(() {
        _completed[index] = !value;
        _habits[index]['completedToday'] = !value;
      });
    }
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
        Navigator.pushReplacementNamed(context, '/friends');
        break;
      case 4:
        Navigator.pushReplacementNamed(context, '/settings');
        break;
      case 5:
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
        currentIndex: 0,
        onTap: _onNavTap,
      ),
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildErrorState(theme, _errorMessage!)
              : _buildHomeContent(theme),
    );
  }

  Widget _buildErrorState(ThemeData theme, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _errorMessage = null;
                  _isLoading = true;
                  _dataLoaded = false;
                });
                _loadUserData();
              },
              child: Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent(ThemeData theme) {
    final name = _userData?['name'] ?? 'Friend';
    final List habits = _userData?['habits'] ?? [];
    
    if (!_dataLoaded) {
      return const Center(child: CircularProgressIndicator());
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
              child: _habits.isEmpty 
                  ? _buildEmptyState(theme)
                  : ListView(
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
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 64,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            'No habits set yet!',
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Complete onboarding to set up your habits.',
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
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
                onChanged: (val) {
                  if (val != null) {
                    _updateHabitStatus(index, val);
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
