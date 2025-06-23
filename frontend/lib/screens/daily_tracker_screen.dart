import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../base.dart';

class DailyTrackerScreen extends StatefulWidget {
  const DailyTrackerScreen({super.key});

  @override
  State<DailyTrackerScreen> createState() => _DailyTrackerScreenState();
}

class _DailyTrackerScreenState extends State<DailyTrackerScreen> {
  late List<Map<String, dynamic>> _habits;
  late List<bool> _completed;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final List? passedHabits = args?['habits'] as List?;
    _habits = passedHabits != null
        ? List<Map<String, dynamic>>.from(passedHabits)
        : [
            {'title': 'Go for a walk', 'subtitle': '10:00 AM'},
            {'title': 'Drink water', 'subtitle': 'x 2 times a day'},
            {'title': 'Read', 'subtitle': 'After dinner'},
            {'title': 'Sleep by midnight', 'subtitle': ''},
          ];
    _completed = List<bool>.filled(_habits.length, false);
  }

  @override
  Widget build(BuildContext context) {
    int remaining = _completed.where((c) => !c).length;

    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF6),
      bottomNavigationBar: _buildBottomNavBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            children: [
              _buildGreetingHeader(),
              const SizedBox(height: 24),
              Expanded(
                child: Column(
                  children: List.generate(_habits.length, (index) {
                    return _buildHabitCard(index);
                  }),
                ),
              ),
              Text(
                remaining == 0
                    ? "You're all done today! 🎉"
                    : "Only $remaining left today!",
                style: const TextStyle(
                  color: Color(0xFF3F8CFF),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGreetingHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'HI ANUSHKA 👋',
          style: GoogleFonts.bungee(
            fontWeight: FontWeight.w400,
            fontSize: 26,
          ),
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

  Widget _buildHabitCard(int index) {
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
                  setState(() => _completed[index] = val!);
                },
                shape: const CircleBorder(),
                checkColor: Colors.white,
                activeColor: isSleepHabit ? const Color(0xFF7A72F9) : const Color(0xFF63C469),
                side: BorderSide(color: Colors.grey.shade400, width: 2),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _habits[index]['title'] ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  if ((_habits[index]['subtitle'] ?? '').isNotEmpty)
                    Text(
                      _habits[index]['subtitle'] ?? '',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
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
                color: const Color(0xFF7A72F9),
                minHeight: 5,
                borderRadius: BorderRadius.circular(5),
              ),
            )
        ],
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return BottomNavigationBar(
      currentIndex: 2,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colors.deepPurple,
      unselectedItemColor: Colors.grey.shade400,
      showSelectedLabels: false,
      showUnselectedLabels: false,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Companion'),
        BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded), label: 'Tracker'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
      ],
    );
  }
} 