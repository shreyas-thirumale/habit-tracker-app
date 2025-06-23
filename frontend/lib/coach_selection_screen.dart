import 'package:flutter/material.dart';
import 'base.dart';
import 'agent_chat_screen.dart';

class CoachSelectionScreen extends StatefulWidget {
  const CoachSelectionScreen({super.key});

  @override
  State<CoachSelectionScreen> createState() => _CoachSelectionScreenState();
}

class _CoachSelectionScreenState extends State<CoachSelectionScreen> {
  int? _selectedIndex;
  final TextEditingController _customController = TextEditingController();

  static const Color buttonColor = Color(0xFF9B8AFB);
  static const Color textColor = Color(0xFF222222);
  static const Color cardBorderColor = Color(0xFF9B8AFB);
  static const Color cardBg = Colors.white;
  static const Color cardIconPurple = Color(0xFF7C5CFA);
  static const Color cardIconBlue = Color(0xFF4B7BE5);
  static const Color cardIconGreen = Color(0xFF4CAF50);
  static const Color cardIconYellow = Color(0xFFFFB300);

  final List<_Coach> _coaches = [
    _Coach(
      name: 'David Goggins',
      label: 'David',
      quote: "Make sure they're terrified of you.",
      icon: Icons.fitness_center,
      iconColor: cardIconPurple,
    ),
    _Coach(
      name: 'Soft Coach',
      label: 'Soft',
      quote: "Take a breath. You've got this.",
      icon: Icons.spa,
      iconColor: cardIconGreen,
    ),
    _Coach(
      name: 'Carl Sagan',
      label: 'Carl',
      quote: 'Somewhere, something incredible…',
      icon: Icons.auto_awesome,
      iconColor: cardIconBlue,
    ),
    _Coach(
      name: 'Faith Coach',
      label: 'Faith',
      quote: 'Let yourself be guided by grace.',
      icon: Icons.emoji_objects,
      iconColor: cardIconYellow,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          const Text(
            "Choose your coach",
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Select a voice that motivates you best.",
            style: TextStyle(
              fontSize: 16,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.1,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: List.generate(_coaches.length, (index) {
                final coach = _coaches[index];
                final selected = _selectedIndex == index;
                return _buildCoachCard(coach, selected, index);
              }),
            ),
          ),
          const SizedBox(height: 12),
          _buildCustomCoachInput(),
        ],
      ),
      bottomNav: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: buttonColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            onPressed: _selectedIndex != null || _customController.text.isNotEmpty
             ? () {
        final coachName = _selectedIndex != null
            ? _coaches[_selectedIndex!].name
            : _customController.text;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AgentChatScreen(coachName: coachName),
          ),
        );
      }
    : null,
            child: const Text(
              "Continue with this coach",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCoachCard(_Coach coach, bool selected, int index) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
          _customController.clear();
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(18),
          border: selected
              ? Border.all(color: cardBorderColor, width: 2)
              : Border.all(color: Colors.transparent, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(coach.icon, color: coach.iconColor, size: 32),
            const SizedBox(height: 8),
            Text(
              coach.label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: textColor,
              ),
            ),
            Text(
              coach.name == coach.label ? "Coach" : coach.name,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 13,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '"${coach.quote}"',
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black87,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomCoachInput() {
    return TextField(
      controller: _customController,
      onTap: () {
        setState(() {
          _selectedIndex = null;
        });
      },
      decoration: InputDecoration(
        hintText: "Type your own",
        filled: true,
        fillColor: Colors.grey[200],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      style: const TextStyle(fontSize: 16, color: textColor),
    );
  }
}

class _Coach {
  final String name;
  final String label;
  final String quote;
  final IconData icon;
  final Color iconColor;

  const _Coach({
    required this.name,
    required this.label,
    required this.quote,
    required this.icon,
    required this.iconColor,
  });
} 