import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:frontend/base.dart';
import 'package:frontend/shared_components/bottom_nav_bar.dart';
import 'package:frontend/features/agent/data/ai_suggestion_service.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/services/navigation_service.dart';
import 'package:frontend/services/logger.dart';
import 'package:frontend/routes/routes.dart';
import 'package:frontend/utils/timestamp_formatter.dart';

class AgentChatScreen extends StatefulWidget {
  const AgentChatScreen({super.key});

  @override
  State<AgentChatScreen> createState() => _AgentChatScreenState();
}

class _AgentChatScreenState extends State<AgentChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  final ScrollController _scrollController = ScrollController();
  Map<String, dynamic>? _coachMessages;
  String _coachName = 'Coach';
  bool _loading = true;
  bool _initialized = false;
  int? _selectedCoachId;

  // Available coaches for dropdown
  final Map<String, String> _availableCoaches = {
    'David Goggins': '💪',
    'Soft Coach': "❤️",
    'Carl Sagan': "🧠",
    'Faith Coach': "🙏",
  };

  // Rule-based responses for each coach
  final Map<String, Map<String, String>> _coachRules = {
    'David Goggins': {
      'tired': "That's when you push harder! Stay hard!",
      'motivation': "Motivation is fleeting. Discipline is everything.",
      'fail': "Embrace failure. It's fuel for greatness.",
      'success': "Success is earned in the dark, when no one is watching.",
      'pain': "Pain is temporary. Push through!",
    },
    'Soft Coach': {
      'tired': "It's okay to rest. Listen to your body.",
      'motivation': "Let's find a gentle way to get started.",
      'fail': "Mistakes are part of learning. Be kind to yourself.",
      'success': "Celebrate every small win!",
      'pain': "Take care of yourself. Rest if you need to.",
    },
    'Carl Sagan': {
      'tired': "Even stars need to rest before they shine again.",
      'motivation':
          "Curiosity is the best motivator. What will you discover today?",
      'fail': "Every failure is a data point in the cosmos of your journey.",
      'success': "We are made of star stuff, destined for greatness.",
      'pain': "Pain is a signal from the universe. Listen, learn, adapt.",
    },
    'Faith Coach': {
      'tired': "Let grace give you strength when you are weary.",
      'motivation': "Have faith in your purpose. You are guided.",
      'fail': "Every setback is a setup for a comeback.",
      'success': "Give thanks for your progress, no matter how small.",
      'pain': "Trust that you are being shaped for something greater.",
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
    if (!_initialized) {
      _initializeChat();
    }
  }

  Future<void> _sendMessage(String message) async {
    if (message.trim().isEmpty) return;

    // Add user message
    setState(() {
      _messages.add({
        'role': 'user',
        'content': message,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
    });

    _controller.clear();
    _scrollToBottom();

    // Show typing indicator
    setState(() {
      _messages.add({
        'role': 'assistant',
        'content': '...',
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'isTyping': true,
      });
    });
    _scrollToBottom();

    try {
      // Get user context from Firestore
      final user = AuthService.user;
      Map<String, dynamic>? userContext;

      if (user != null) {
        final doc = await AuthService.userDoc.get();
        if (doc.exists) {
          userContext = doc.data() as Map<String, dynamic>?;
        }
      }

      // Get AI response
      final response = await AIAgentService.getAgentResponse(
        userMessage: message,
        coachType: _coachName,
        conversationHistory: _messages
            .where((m) => m['isTyping'] != true)
            .toList(),
        userContext: userContext,
      );

      // Remove typing indicator and add AI response
      setState(() {
        _messages.removeWhere((m) => m['isTyping'] == true);
        _messages.add({
          'role': 'assistant',
          'content': response,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        });
      });

      _scrollToBottom();

      // Save conversation to local storage
      _saveConversation();
    } catch (e) {
      Log.e('Error getting AI response', e);

      // Remove typing indicator and show error
      setState(() {
        _messages.removeWhere((m) => m['isTyping'] == true);
        _messages.add({
          'role': 'assistant',
          'content':
              'Sorry, I\'m having trouble responding right now. Please try again.',
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        });
      });
      _scrollToBottom();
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

  Future<void> _saveConversation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final conversationData = jsonEncode(_messages);
      await prefs.setString(
        'agent_conversation_${_coachName.replaceAll(' ', '_')}',
        conversationData,
      );
    } catch (e) {
      Log.e('Error saving conversation', e);
    }
  }

  Future<void> _saveSelectedCoach() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({
              'coach': _coachName,
              'coachType':
                  _coachName, // optional if you also want to change coachType
            });
      }

      // Still save locally if you want
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selected_coach', _coachName);
    } catch (e) {
      print('Error saving selected coach: $e');
    }
  }

  Future<String?> _loadSelectedCoach() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('selected_coach');
    } catch (e) {
      print('Error loading selected coach: $e');
      return null;
    }
  }

  Future<void> _loadConversation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final conversationData = prefs.getString(
        'agent_conversation_${_coachName.replaceAll(' ', '_')}',
      );
      if (conversationData != null) {
        final List<dynamic> loadedMessages = jsonDecode(conversationData);
        setState(() {
          _messages.clear();
          _messages.addAll(
            loadedMessages.map((m) => Map<String, dynamic>.from(m)),
          );
        });
      } else {
        // Clear messages if no conversation exists for this coach
        setState(() {
          _messages.clear();
        });
      }
    } catch (e) {
      Log.e('Error loading conversation', e);
    }
  }

  Future<void> _initializeChat() async {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    String? coachName;
    bool usedArgument = false;

    final savedCoach = await _loadSelectedCoach();
    if (savedCoach != null && _availableCoaches.containsKey(savedCoach)) {
      coachName = savedCoach;
      print('Loaded saved coach: $coachName');
    } else if (args != null &&
        args['coach'] != null &&
        args['coach']['name'] != null &&
        args['coach']['name'] != 'Coach') {
      coachName = args['coach']['name'];
      usedArgument = true;
      Log.i('Coach from arguments: $coachName');
    }
    if (!usedArgument) {
      final user = AuthService.user;
      Log.i('Current user: ${user?.uid ?? 'null'}');
      if (user != null) {
        final doc = await AuthService.userDoc.get();
        Log.i('Firestore doc exists: ${doc.exists}');
        Log.i('Firestore user doc: ${doc.data()}');
        final coachNameRaw =
            ((doc.data() as Map<String, dynamic>?)?['coach'] as String?) ??
            ((doc.data() as Map<String, dynamic>?)?['coachType'] as String?) ??
            'Coach';
        Log.i('coachNameRaw from Firestore: $coachNameRaw');
        final match = _coachRules.keys.firstWhere(
          (k) =>
              k.toLowerCase().trim() ==
              coachNameRaw.toString().toLowerCase().trim(),
          orElse: () => 'Coach',
        );
        coachName = match;
        Log.i('Fetched coachName (normalized): $coachName');
      } else {
        Log.i('No user found, defaulting to Coach');
        coachName = 'Coach';
      }
    }
    _coachName = coachName ?? 'Coach';

    // Load saved conversation
    await _loadConversation();

    // Add welcome message if no conversation exists
    if (_messages.isEmpty) {
      final welcomeMessage = _getWelcomeMessage(_coachName);
      _messages.add({
        'role': 'assistant',
        'content': welcomeMessage,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
    }

    final String data = await rootBundle.loadString(
      'assets/agent_messages.json',
    );
    final jsonResult = json.decode(data);
    _coachMessages = jsonResult['coaches'];
    setState(() {
      _loading = false;
      _initialized = true;
    });
  }

  String _getWelcomeMessage(String coachName) {
    switch (coachName.toLowerCase()) {
      case 'david goggins':
        return "STAY HARD! I'm here to push you to your limits. What's your mission today?";
      case 'soft coach':
        return "Hello! I'm here to support you with gentle guidance. How are you feeling today?";
      case 'carl sagan':
        return "Welcome to the cosmos of your potential! What wonders will we discover together today?";
      case 'faith coach':
        return "Blessings! I'm here to guide you with faith and hope. What's on your heart today?";
      default:
        return "Hello! I'm your personal coach. How can I help you today?";
    }
  }

  Future<void> _getAIResponse(String userText) async {
    try {
      // Get user context from Firestore
      final user = AuthService.user;
      Map<String, dynamic>? userContext;

      if (user != null) {
        final doc = await AuthService.userDoc.get();
        if (doc.exists) {
          userContext = doc.data() as Map<String, dynamic>?;
        }
      }

      // Get AI response
      final response = await AIAgentService.getAgentResponse(
        userMessage: userText,
        coachType: _coachName,
        conversationHistory: _messages
            .where((m) => m['isTyping'] != true)
            .toList(),
        userContext: userContext,
      );

      // Remove typing indicator and add AI response
      setState(() {
        _messages.removeWhere((m) => m['isTyping'] == true);
        _messages.add({
          'role': 'assistant',
          'content': response,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        });
      });

      _scrollToBottom();

      // Save conversation to local storage
      _saveConversation();
    } catch (e) {
      Log.e('Error getting AI response', e);

      // Fallback to rule-based response
      final fallbackResponse = _getFallbackResponse(userText);

      // Remove typing indicator and add fallback response
      setState(() {
        _messages.removeWhere((m) => m['isTyping'] == true);
        _messages.add({
          'role': 'assistant',
          'content': fallbackResponse,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        });
      });
      _scrollToBottom();
    }
  }

  String _getFallbackResponse(String userText) {
    String? response;
    final normalizedCoachName = _coachName.trim();
    final rules = _coachRules[normalizedCoachName] ?? {};
    final lower = userText.toLowerCase();

    for (final keyword in rules.keys) {
      if (lower.contains(keyword)) {
        response = rules[keyword];
        break;
      }
    }

    if (response == null && _coachMessages != null) {
      final coachSet =
          _coachMessages![normalizedCoachName] ?? _coachMessages!['Coach'];
      final List<dynamic> responses =
          (coachSet != null && coachSet['messages'] != null)
          ? coachSet['messages']
          : [];
      if (responses.isNotEmpty) {
        response = (responses..shuffle()).first;
      }
    }

    return response ??
        "I'm not sure how to respond to that, but I'm here to help!";
  }

  void _onBackToHome(BuildContext context) {
    Nav.clearAndGo(context, Routes.home);
  }

  void _onNavTap(int index) {
    if (index == 5) return; // Already on Agent
    switch (index) {
      case 0:
        Nav.replace(context, Routes.home);
        break;
      case 1:
        Nav.replace(context, Routes.companion);
        break;
      case 2:
        Nav.replace(context, Routes.tracker);
        break;
      case 3:
        Nav.replace(context, Routes.friends);
        break;
      case 4:
        Nav.replace(context, Routes.settings);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show loading indicator while fetching coach/persona
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return BaseScreen(
      showAppBar: true,
      title: "Coach's Corner",
      onBack: () => _onBackToHome(context),
      bottomNav: BottomNavBar(currentIndex: 5, onTap: _onNavTap),
      child: Column(
        children: [
          Container(
            color: Colors.white,
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                DropdownButton<String>(
                  focusColor: Colors.transparent,
                  value: _coachName,
                  menuWidth: 200,
                  isExpanded: false,
                  underline: Container(
                    height: 1,
                    width: 20,
                    color: const Color.fromARGB(108, 158, 158, 158),
                  ),
                  items: _availableCoaches.keys.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(
                        value + ' ' + _availableCoaches[value]!,
                        style: const TextStyle(fontSize: 18),
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (String? value) async {
                    if (value != null && value != _coachName) {
                      // Show a loading state if you want (optional)
                      setState(() {
                        _loading = true;
                      });

                      try {
                        // Save conversation before switching coach
                        await _saveConversation();

                        // Update coach locally
                        setState(() {
                          _coachName = value;
                        });

                        // Save selected coach to SharedPreferences
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setString('selected_coach', _coachName);

                        // Update coach in Firestore
                        final user = FirebaseAuth.instance.currentUser;
                        if (user != null) {
                          await FirebaseFirestore.instance
                              .collection('users')
                              .doc(user.uid)
                              .update({
                                'coach': _coachName,
                                'coachType': _coachName, // optional
                              });
                        }

                        // Load conversation for new coach
                        await _loadConversation();

                        // Add welcome message if conversation is empty
                        if (_messages.isEmpty) {
                          final welcomeMessage = _getWelcomeMessage(_coachName);
                          setState(() {
                            _messages.add({
                              'role': 'assistant',
                              'content': welcomeMessage,
                              'timestamp':
                                  DateTime.now().millisecondsSinceEpoch,
                            });
                          });
                        }
                      } catch (e) {
                        print('Error updating coach: $e');
                      } finally {
                        setState(() {
                          _loading = false;
                        });
                      }
                    }
                  },
                ),

                TextButton(
                  onPressed: () {},
                  child: Align(
                    alignment: Alignment.center,
                    child: Text(
                      "...",
                      style: TextStyle(
                        fontSize: 20,
                        color: Color.fromARGB(255, 56, 55, 58),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['role'] == 'user';
                final isTyping = msg['isTyping'] == true;

                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.75,
                    ),
                    child: Column(
                      crossAxisAlignment: isUser
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isUser
                                ? const Color(0xFF9B8AFB)
                                : const Color.fromARGB(255, 237, 237, 237),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: isTyping
                              ? const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Text('Typing...'),
                                  ],
                                )
                              : Text(
                                  msg['content'] ?? msg['text'] ?? '',
                                  style: TextStyle(
                                    color: isUser
                                        ? const Color.fromARGB(
                                            255,
                                            255,
                                            255,
                                            255,
                                          )
                                        : Colors.black87,
                                    fontSize: 16,
                                  ),
                                ),
                        ),
                        if (!isTyping && msg['timestamp'] != null)
                          Padding(
                            padding: EdgeInsets.only(
                              top: 4,
                              left: isUser ? 0 : 8,
                              right: isUser ? 8 : 0,
                            ),
                            child: Semantics(
                              label:
                                  'Message sent at ${TimestampFormatter.formatTimeOnly(msg['timestamp'])}',
                              child: Text(
                                TimestampFormatter.formatTimeOnly(
                                  msg['timestamp'],
                                ),
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ),
                      ],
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
                    decoration: InputDecoration(
                      hintText: 'Type your message...',
                      border: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: const Color.fromARGB(31, 0, 0, 0),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: const Color.fromARGB(31, 0, 0, 0),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: const Color(0xFF9B8AFB)),
                      ),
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
