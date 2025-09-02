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
import 'package:frontend/features/agent/data/conversation_history_service.dart';
import 'package:frontend/features/agent/data/conversation_history_model.dart';
import 'package:frontend/features/agent/presentation/widgets/conversation_history_panel.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:frontend/services/navigation_service.dart';
import 'package:frontend/services/logger.dart';
import 'package:frontend/routes/routes.dart';
import 'package:frontend/utils/timestamp_formatter.dart';
import 'package:frontend/shared_components/loading_indicator_screen.dart'; // New import
import 'package:frontend/features/agent/presentation/widgets/chat_header.dart'; // New import
import 'package:frontend/features/agent/presentation/widgets/message_list.dart'; // New import
import 'package:frontend/features/agent/presentation/widgets/message_input.dart'; // New import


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
  bool _showHistoryPanel = false;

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
      final conversationId = ConversationHistoryService.getConversationId(_coachName);
      await ConversationHistoryService.saveConversationData(conversationId, _messages);
      
      // Update conversation history
      if (_messages.isNotEmpty) {
        final lastMessage = _messages.last;
        final messageContent = lastMessage['content'] as String? ?? '';
        final coachEmoji = _availableCoaches[_coachName] ?? '🤖';
        
        await ConversationHistoryService.updateConversationHistory(
          coachName: _coachName,
          lastMessage: messageContent,
          messageCount: _messages.length,
          coachEmoji: coachEmoji,
        );
      }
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
      final conversationId = ConversationHistoryService.getConversationId(_coachName);
      final conversationData = await ConversationHistoryService.getConversationData(conversationId);
      
      if (conversationData != null) {
        setState(() {
          _messages.clear();
          _messages.addAll(conversationData);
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

  Future<void> _switchToConversation(ConversationHistoryEntry conversation) async {
    try {
      setState(() {
        _loading = true;
      });

      // Save current conversation
      await _saveConversation();

      // Load the selected conversation
      final conversationData = await ConversationHistoryService.getConversationData(conversation.id);
      
      if (conversationData != null) {
        setState(() {
          _coachName = conversation.coachName;
          _messages.clear();
          _messages.addAll(conversationData);
        });
      } else {
        // If no conversation data found, start fresh with the coach
        setState(() {
          _coachName = conversation.coachName;
          _messages.clear();
        });
        
        // Add welcome message
        final welcomeMessage = _getWelcomeMessage(_coachName);
        _messages.add({
          'role': 'assistant',
          'content': welcomeMessage,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        });
      }

      // Update selected coach in preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selected_coach', _coachName);

      // Update Firestore if user is logged in
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({
              'coach': _coachName,
              'coachType': _coachName,
            });
      }
    } catch (e) {
      Log.e('Error switching conversation', e);
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  void _toggleHistoryPanel() {
    setState(() {
      _showHistoryPanel = !_showHistoryPanel;
    });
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
    if (_loading) {
      return const LoadingIndicatorScreen();
    }
    
    return Stack(
      children: [
        BaseScreen(
          showAppBar: true,
          title: "Coach's Corner",
          onBack: () => _onBackToHome(context),
          bottomNav: BottomNavBar(currentIndex: 5, onTap: _onNavTap),
          child: Column(
            children: [
              ChatHeader(
                currentCoachName: _coachName,
                availableCoaches: _availableCoaches,
                onCoachChanged: (value) async {
                  if (value != null && value != _coachName) {
                    setState(() {
                      _loading = true;
                    });
                    try {
                      await _saveConversation();
                      setState(() {
                        _coachName = value;
                      });
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setString('selected_coach', _coachName);
                      final user = FirebaseAuth.instance.currentUser;
                      if (user != null) {
                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(user.uid)
                            .update({
                              'coach': _coachName,
                              'coachType': _coachName,
                            });
                      }
                      await _loadConversation();
                      if (_messages.isEmpty) {
                        final welcomeMessage = _getWelcomeMessage(_coachName);
                        setState(() {
                          _messages.add({
                            'role': 'assistant',
                            'content': welcomeMessage,
                            'timestamp': DateTime.now().millisecondsSinceEpoch,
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
                onMenuPressed: _toggleHistoryPanel,
              ),
              MessageList(
                messages: _messages,
                scrollController: _scrollController,
              ),
              MessageInput(
                controller: _controller,
                onSendMessage: _sendMessage,
              ),
            ],
          ),
        ),
        
        // History Panel Overlay
        if (_showHistoryPanel)
          ConversationHistoryPanel(
            onConversationSelected: _switchToConversation,
            onClose: () => setState(() => _showHistoryPanel = false),
          ),
      ],
    );
  }
}
