import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../base.dart';
import '../shared_components/bottom_nav_bar.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int _currentStreak = 0;
  int _longestStreak = 0;
  int _missedDays = 0;
  bool _loading = true;
  String? _errorMessage;

  List<Map<String, dynamic>> _habits = [];
  Map<String, int> _habitCompletions = {}; // habitTitle -> completions this week
  Map<String, int> _habitTarget = {}; // habitTitle -> target completions this week

  @override
  void initState() {
    super.initState();
    _fetchStreak();
    _fetchProgressData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fetchProgressData();
  }

  Future<void> _fetchStreak() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _loading = false;
        _errorMessage = 'You must be signed in to view your progress.';
      });
      return;
    }
    try {
      // Fetch user profile to get account creation date
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final createdAt = userDoc.data()?['createdAt'];
      final checkinsSnap = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('checkins')
        .orderBy('timestamp', descending: false)
        .get();
      final now = DateTime.now();
      Set<String> days = {};
      DateTime? firstCheckinDate;
      for (var doc in checkinsSnap.docs) {
        final ts = doc['timestamp'];
        if (ts == null) continue;
        final dt = ts.toDate();
        days.add("${dt.year}-${dt.month}-${dt.day}");
        if (firstCheckinDate == null || dt.isBefore(firstCheckinDate)) {
          firstCheckinDate = dt;
        }
      }
      // Determine start date
      DateTime? startDate;
      if (createdAt != null) {
        startDate = createdAt.toDate();
      } else if (firstCheckinDate != null) {
        startDate = firstCheckinDate;
      }
      // If no createdAt and no check-ins, missed days = 0
      if (startDate == null) {
        setState(() {
          _currentStreak = 0;
          _longestStreak = 0;
          _missedDays = 0;
          _loading = false;
          _errorMessage = null;
        });
        return;
      }
      // If user is new today, don't count any missed days
      final todayDate = DateTime(now.year, now.month, now.day);
      final startDateOnly = DateTime(startDate.year, startDate.month, startDate.day);
      if (startDateOnly.isAtSameMomentAs(todayDate)) {
        // Check if user has a check-in today
        String todayKey = "${todayDate.year}-${todayDate.month}-${todayDate.day}";
        bool checkedInToday = days.contains(todayKey);
        setState(() {
          _currentStreak = checkedInToday ? 1 : 0;
          _longestStreak = checkedInToday ? 1 : 0;
          _missedDays = 0;
          _loading = false;
          _errorMessage = null;
        });
        return;
      }
      // Calculate current streak, longest streak, and missed days
      int streak = 0;
      int longestStreak = 0;
      int missedDays = 0;
      DateTime day = DateTime(now.year, now.month, now.day);
      int tempStreak = 0;
      bool broken = false;
      // Go from today back to account creation date or first check-in
      while (!day.isBefore(DateTime(startDate.year, startDate.month, startDate.day))) {
        String dayKey = "${day.year}-${day.month}-${day.day}";
        if (days.contains(dayKey)) {
          tempStreak++;
          if (!broken) streak = tempStreak; // current streak is only the first run of consecutive days from today
        } else {
          if (tempStreak > longestStreak) longestStreak = tempStreak;
          tempStreak = 0;
          missedDays++;
          if (!broken) {
            broken = true; // break current streak at first missed day
          }
        }
        day = day.subtract(const Duration(days: 1));
      }
      if (tempStreak > longestStreak) longestStreak = tempStreak;
      setState(() {
        _currentStreak = streak;
        _longestStreak = longestStreak;
        _missedDays = missedDays;
        _loading = false;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _errorMessage = 'Failed to load progress: \\${e.toString()}';
      });
    }
  }

  Future<void> _fetchProgressData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _loading = false;
        _errorMessage = 'You must be signed in to view your progress.';
      });
      return;
    }
    try {
      // Fetch user profile to get habits
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final data = userDoc.data()!;
      final habits = List<Map<String, dynamic>>.from(data['habits'] ?? []);
      _habits = habits;
      // Use completedCount for progress
      Map<String, int> completions = {};
      Map<String, int> targets = {};
      for (final habit in _habits) {
        final title = habit['title'] as String? ?? '';
        final completedCount = habit['completedCount'] ?? 0;
        completions[title] = completedCount;
        // Determine target completions for reference
        String freq = (habit['frequency'] as String? ?? '').toLowerCase();
        int target = 0;
        if (freq.contains('x/week')) {
          final n = int.tryParse(freq.split('x')[0].trim()) ?? 0;
          target = n;
        } else if (freq == 'daily') {
          target = 7;
        } else {
          target = 1;
        }
        targets[title] = target;
      }
      setState(() {
        _habitCompletions = completions;
        _habitTarget = targets;
        _loading = false;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _errorMessage = 'Failed to load progress: \\${e.toString()}';
      });
    }
  }

  void _onBackToHome(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
  }

  void _onNavTap(int index) {
    if (index == 2) return; // Already on Tracker
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/home');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/companion');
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
      showAppBar: true,
      title: 'Progress',
      onBack: () => _onBackToHome(context),
      bottomNav: BottomNavBar(
        currentIndex: 2,
        onTap: _onNavTap,
      ),
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Text(
                      _errorMessage!,
                      style: theme.textTheme.bodyLarge?.copyWith(color: Colors.red, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        Center(
                          child: Text(
                            'Your Progress',
                            style: theme.textTheme.displayLarge?.copyWith(fontWeight: FontWeight.w900),
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Stat cards
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _StatCard(
                              icon: Icons.local_fire_department,
                              label: 'Current\nstreak',
                              value: _currentStreak > 0 ? '$_currentStreak' : '0',
                              highlight: true,
                            ),
                            _StatCard(label: 'Longest\nstreak', value: '$_longestStreak'),
                            _StatCard(label: 'Missed\ndays', value: '$_missedDays'),
                          ],
                        ),
                        const SizedBox(height: 32),
                        // Dynamic habit progress rows
                        ..._habits.map((habit) {
                          final title = habit['title'] as String? ?? '';
                          final freq = habit['frequency'] as String? ?? '';
                          final completed = _habitCompletions[title] ?? 0;
                          final target = _habitTarget[title] ?? 1;
                          final percent = target > 0 ? (completed / target).clamp(0.0, 1.0) : 0.0;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(title, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                                  Text('$completed / $target total', style: theme.textTheme.bodyLarge),
                                ],
                              ),
                              const SizedBox(height: 6),
                              LinearProgressIndicator(
                                value: percent,
                                minHeight: 8,
                                backgroundColor: Colors.grey[200],
                                valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
                              ),
                              const Divider(height: 28),
                            ],
                          );
                        }).toList(),
                        const SizedBox(height: 24),
                        // Motivational card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Colors.purple[100],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.pets, size: 32, color: Colors.purple),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  _currentStreak > 0
                                      ? 'Good job! You\'ve been consistent for $_currentStreak days!'
                                      : 'Don\'t give up! Start again and build your streak!',
                                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData? icon;
  final String label;
  final String value;
  final bool highlight;
  const _StatCard({this.icon, required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade200, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null)
              Icon(icon, color: highlight ? Colors.orange : Colors.grey, size: 28),
            if (icon != null) const SizedBox(height: 6),
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.displayMedium?.copyWith(fontWeight: FontWeight.w900, color: Colors.black),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
} 