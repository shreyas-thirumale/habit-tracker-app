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
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: null,
        centerTitle: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                widget.coachName,
                style: theme.textTheme.displayLarge?.copyWith(fontWeight: FontWeight.w900),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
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
                  _buildActionButton(theme, 'Thanks!'),
                  _buildActionButton(theme, 'Show my progress'),
                  _buildActionButton(theme, 'Remind me later'),
                ],
              ),
              const Spacer(),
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