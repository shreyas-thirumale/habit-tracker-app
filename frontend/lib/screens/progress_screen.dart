import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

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

  @override
  void initState() {
    super.initState();
    _fetchStreak();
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Example data
    final List<int> completions = [4, 5, 6, 4, 5, 7, 6];
    final List<String> days = ['Mon', 'Wed', 'Fri', 'Sun', 'May', ' ', ' '];
    final List<bool> meditationWeek = [true, true, false, true, true, true, false, true, true, true, false, true, true, true];
    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: SafeArea(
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
                          // Habit progress rows
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Drink water', style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                              Text('80% complete', style: theme.textTheme.bodyLarge),
                            ],
                          ),
                          const Divider(height: 28),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Meditation', style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                              Text('6 / 10 this week', style: theme.textTheme.bodyLarge),
                            ],
                          ),
                          const SizedBox(height: 8),
                          // Week grid
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: List.generate(14, (i) {
                                return Container(
                                  width: 18,
                                  height: 18,
                                  margin: const EdgeInsets.only(right: 6, bottom: 6),
                                  decoration: BoxDecoration(
                                    color: meditationWeek[i] ? Colors.green[300] : Colors.green[100],
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                );
                              }),
                            ),
                          ),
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
                                    'You\'re 3 days more consistent than last week!',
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