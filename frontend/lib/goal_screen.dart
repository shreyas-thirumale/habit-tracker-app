import 'package:flutter/material.dart';
import 'base.dart';

class GoalScreen extends StatefulWidget {
  const GoalScreen({super.key});

  @override
  State<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends State<GoalScreen> {
  final TextEditingController _controller = TextEditingController();
  String? _selectedTag;

  static const Color buttonColor = Color(0xFF9B8AFB); // from BaseScreen
  static const Color textColor = Color(0xFF222222); // from BaseScreen
  static const Color tagColor = Color(0xFFF0ECFF); // soft purple background for tags

  final List<String> _tags = [
    "Get in shape",
    "Learn something new",
    "Manage stress",
    "Feel more confident",
  ];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: BaseScreen(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              const Text(
                'What goal are you working toward?',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: 'I want to get in shape',
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  suffixIcon: const Icon(Icons.mic, color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  filled: true,
                  fillColor: Colors.grey[200],
                ),
                style: const TextStyle(color: textColor),
              ),
              const SizedBox(height: 16),
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _buildTag("Get in shape")),
                      SizedBox(width: 12),
                      Expanded(child: _buildTag("Learn something new")),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _buildTag("Manage stress")),
                      SizedBox(width: 12),
                      Expanded(child: _buildTag("Feel more confident")),
                    ],
                  ),
                ],
              ),
            ],
          ),
          bottomNav: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: (_selectedTag != null || _controller.text.trim().isNotEmpty)
                      ? buttonColor
                      : buttonColor.withOpacity(0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                onPressed: (_selectedTag != null || _controller.text.trim().isNotEmpty)
                    ? () {
                        // TODO: Navigate to next screen
                      }
                    : null,
                child: const Text(
                  'Continue',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTag(String label) {
    final bool selected = _selectedTag == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTag = label;
          _controller.text = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? buttonColor.withOpacity(0.15) : tagColor,
          borderRadius: BorderRadius.circular(30),
          border: selected ? Border.all(color: buttonColor, width: 2) : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: selected ? buttonColor : textColor,
          ),
        ),
      ),
    );
  }
}