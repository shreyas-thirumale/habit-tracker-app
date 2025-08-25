import 'package:flutter/material.dart';
import '../../base.dart';
import '../../data/mock_data.dart';

class GoalScreen extends StatefulWidget {
  const GoalScreen({super.key});

  @override
  State<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends State<GoalScreen> {
  final TextEditingController _controller = TextEditingController();
  String? _selectedTag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final buttonColor = theme.colorScheme.primary;
    final textColor =
        theme.textTheme.displayLarge?.color ?? const Color(0xFF3C3C3C);
    final tagColor = const Color(0xFFF0ECFF); // soft purple background for tags

    final List<String> _tags = MockData.goals
        .map((g) => g['label'] as String)
        .toList();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: BaseScreen(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                Text(
                  'What goal are you working toward?',
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Pick a goal that matters most to you — you can always change it later!',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),

                const SizedBox(height: 24),
                TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    hintText: 'I want to get in shape',
                    prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                    suffixIcon: Icon(Icons.mic, color: Colors.grey[600]),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                  style: TextStyle(color: textColor, fontSize: 18),
                ),
                const SizedBox(height: 20),
                Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildTag(
                            _tags[0],
                            buttonColor,
                            textColor,
                            tagColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTag(
                            _tags[1],
                            buttonColor,
                            textColor,
                            tagColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTag(
                            _tags[2],
                            buttonColor,
                            textColor,
                            tagColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTag(
                            _tags[3],
                            buttonColor,
                            textColor,
                            tagColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 36),
                // Cat image centered below tags
                Center(
                  child: Image.asset(
                    'assets/sleepcat.png',
                    height: 150,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 150,
                        width: 150,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.pets,
                          size: 60,
                          color: Colors.grey,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                // Motivational text
                Center(
                  child: Text(
                    'You can do this!',
                    style: TextStyle(
                      color: Color(0xFF3F5BF6), // bright blue
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNav: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      (_selectedTag != null ||
                          _controller.text.trim().isNotEmpty)
                      ? buttonColor
                      : buttonColor.withOpacity(0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                onPressed:
                    (_selectedTag != null || _controller.text.trim().isNotEmpty)
                    ? () {
                        final selectedGoal =
                            _selectedTag ?? _controller.text.trim();
                        Navigator.pushNamed(
                          context,
                          '/agent_prompt',
                          arguments: selectedGoal,
                        );
                      }
                    : null,
                child: Text('Continue', style: theme.textTheme.labelLarge),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTag(
    String label,
    Color buttonColor,
    Color textColor,
    Color tagColor,
  ) {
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

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
