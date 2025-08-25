import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CoachChatScreen extends StatefulWidget {
  final String coachName;
  const CoachChatScreen({super.key, this.coachName = 'Coach Luna'});

  @override
  State<CoachChatScreen> createState() => _CoachChatScreenState();
}

class _CoachChatScreenState extends State<CoachChatScreen> {
  List<String> _messages = [];
  bool _loading = true;

  String _avatarForCoach(String coachName) {
    switch (coachName) {
      case 'David Goggins':
        return 'assets/coach.png';
      case 'Soft Coach':
        return 'assets/sleepcat.png';
      case 'Carl Sagan':
        return 'assets/timelineavatar.png';
      case 'Faith Coach':
        return 'assets/habitplanavatar.png';
      default:
        return 'assets/ai_avatar.png';
    }
  }

  String _introForCoach(String coachName) {
    switch (coachName) {
      case 'David Goggins':
        return "No excuses. Let's get after it!";
      case 'Soft Coach':
        return "Take a breath. You've got this.";
      case 'Carl Sagan':
        return "Somewhere, something incredible is waiting to be known.";
      case 'Faith Coach':
        return "Let yourself be guided by grace.";
      default:
        return "You've got this! Let's make a plan you'll stick with.";
    }
  }

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    final String jsonString = await rootBundle.loadString('assets/agent_messages.json');
    final Map<String, dynamic> jsonData = json.decode(jsonString);
    setState(() {
      _messages = List<String>.from(jsonData['messages'] ?? []);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final coachName = widget.coachName;
    return Scaffold(
      backgroundColor: const Color(0xFFFCF9F4),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text('Chat with $coachName', style: const TextStyle(color: Colors.black)),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Speech bubble message above avatar
              Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(16),
                constraints: const BoxConstraints(maxWidth: 300),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  _introForCoach(coachName),
                  style: const TextStyle(
                    fontSize: 26,
                    fontStyle: FontStyle.italic,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              // Centered avatar
              CircleAvatar(
                radius: 120,
                backgroundImage: AssetImage(_avatarForCoach(coachName)),
              ),

              const SizedBox(height: 30),
              // Chat bubbles
              if (_loading)
                const Center(child: CircularProgressIndicator()),
              if (!_loading)
                ..._messages.map((msg) => Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F2FF),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      msg,
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                )),
              // Coach image
              Center(
                child: Image.asset(
                  'assets/coach.png',
                  height: 120,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 120,
                      width: 120,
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
              const SizedBox(height: 24),
              // Action buttons
              Wrap(
                spacing: 16,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  _buildActionButton(Theme.of(context), 'Thanks!'),
                  _buildActionButton(Theme.of(context), 'Show my progress'),
                  _buildActionButton(Theme.of(context), 'Remind me later'),
                ],
              ),
              // const Spacer(),
              const SizedBox(height: 24),
              // Input field
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Want to say something?',
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.mic_none, color: Colors.grey),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(ThemeData theme, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Builder(
        builder: (context) => ElevatedButton(
          onPressed: () {
            if (label == 'Show my progress') {
              Navigator.pushReplacementNamed(
                context,
                '/tracker',
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            elevation: 0,
          ),
          child: Text(label),
        ),
      ),
    );
  }
} 