import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../base.dart';
import '../shared_components/bottom_nav_bar.dart';

class AgentChatScreen extends StatefulWidget {
  const AgentChatScreen({super.key});

  @override
  State<AgentChatScreen> createState() => _AgentChatScreenState();
}

class _AgentChatScreenState extends State<AgentChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = [];
  final ScrollController _scrollController = ScrollController();
  Map<String, dynamic>? _coachMessages;
  String _coachName = 'Coach';
  bool _loading = true;

  // Rule-based responses for each coach
  final Map<String, Map<String, String>> _coachRules = {
    'David Goggins': {
      'tired': "That's when you push harder! Stay hard!",
      'motivation': "Motivation is fleeting. Discipline is everything.",
      'fail': "Embrace failure. It's fuel for greatness.",
      'success': "Success is earned in the dark, when no one is watching.",
      'pain': "Pain is temporary. Push through!"
    },
    'Soft Coach': {
      'tired': "It's okay to rest. Listen to your body.",
      'motivation': "Let's find a gentle way to get started.",
      'fail': "Mistakes are part of learning. Be kind to yourself.",
      'success': "Celebrate every small win!",
      'pain': "Take care of yourself. Rest if you need to."
    },
    'Carl Sagan': {
      'tired': "Even stars need to rest before they shine again.",
      'motivation': "Curiosity is the best motivator. What will you discover today?",
      'fail': "Every failure is a data point in the cosmos of your journey.",
      'success': "We are made of star stuff, destined for greatness.",
      'pain': "Pain is a signal from the universe. Listen, learn, adapt."
    },
    'Faith Coach': {
      'tired': "Let grace give you strength when you are weary.",
      'motivation': "Have faith in your purpose. You are guided.",
      'fail': "Every setback is a setup for a comeback.",
      'success': "Give thanks for your progress, no matter how small.",
      'pain': "Trust that you are being shaped for something greater."
    },
  };

  @override
  void initState() {
    super.initState();
    // Can't use ModalRoute in initState, so defer to didChangeDependencies
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    String? coachName;
    bool usedArgument = false;
    if (args != null && args['coach'] != null && args['coach']['name'] != null && args['coach']['name'] != 'Coach') {
      coachName = args['coach']['name'];
      usedArgument = true;
      print('Coach from arguments: ' + coachName.toString());
    }
    if (!usedArgument) {
      final user = FirebaseAuth.instance.currentUser;
      print('Current user: ' + (user?.uid ?? 'null'));
      if (user != null) {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        print('Firestore doc exists: ' + doc.exists.toString());
        print('Firestore user doc: ' + doc.data().toString());
        final coachNameRaw = doc.data()?['coach'] ?? doc.data()?['coachType'] ?? 'Coach';
        print('coachNameRaw from Firestore: ' + coachNameRaw.toString());
        final match = _coachRules.keys.firstWhere(
          (k) => k.toLowerCase().trim() == coachNameRaw.toString().toLowerCase().trim(),
          orElse: () => 'Coach',
        );
        coachName = match;
        print('Fetched coachName (normalized): ' + coachName.toString());
      } else {
        print('No user found, defaulting to Coach');
        coachName = 'Coach';
      }
    }
    _coachName = coachName ?? 'Coach';

    final String data = await rootBundle.loadString('assets/agent_messages.json');
    final jsonResult = json.decode(data);
    _coachMessages = jsonResult['coaches'];
    setState(() {
      _loading = false;
    });
  }

  void _sendMessage(String text) {
    print('Sending: ' + text); // Debug print
    if (text.trim().isEmpty) return;
    setState(() {
      _messages.add({'role': 'user', 'text': text});
    });
    _scrollToBottom();
    _respond(text);
    _controller.clear();
  }

  void _respond(String userText) {
    String? response;
    final normalizedCoachName = _coachName.trim();
    final rules = _coachRules[normalizedCoachName] ?? {};
    final lower = userText.toLowerCase();
    print('Current coach: "$_coachName" (normalized: "$normalizedCoachName")');
    print('Available coaches: ${_coachRules.keys}');
    print('User input: "$lower"');
    print('Checking keywords: ${rules.keys}');
    for (final keyword in rules.keys) {
      if (lower.contains(keyword)) {
        print('Matched keyword: "$keyword"');
        response = rules[keyword];
        break;
      }
    }
    if (response == null && _coachMessages != null) {
      final coachSet = _coachMessages![normalizedCoachName] ?? _coachMessages!['Coach'];
      final List<dynamic> responses = (coachSet != null && coachSet['messages'] != null)
          ? coachSet['messages']
          : [];
      if (responses.isNotEmpty) {
        response = (responses..shuffle()).first;
      }
    }
    if (response == null) {
      response = "I'm not sure how to respond to that, but I'm here to help!";
    }
    if (response != null) {
      Future.delayed(const Duration(milliseconds: 500), () {
        setState(() {
          _messages.add({'role': 'agent', 'text': response!});
        });
        _scrollToBottom();
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _onBackToHome(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
  }

  void _onNavTap(int index) {
    if (index == 4) return; // Already on Agent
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
        Navigator.pushReplacementNamed(context, '/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show loading indicator while fetching coach/persona
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return BaseScreen(
      showAppBar: true,
      title: "Chat with $_coachName",
      onBack: () => _onBackToHome(context),
      bottomNav: BottomNavBar(
        currentIndex: 4,
        onTap: _onNavTap,
      ),
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['role'] == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser ? const Color(0xFF9B8AFB) : const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      msg['text'] ?? '',
                      style: TextStyle(
                        color: isUser ? Colors.white : Colors.black87,
                        fontSize: 18,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Type your message...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: _sendMessage,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () => _sendMessage(_controller.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
