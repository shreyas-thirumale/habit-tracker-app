import 'dart:convert';
import 'package:http/http.dart' as http;

class AISuggestionService {
  static Future<List<Map<String, dynamic>>> getHabitSuggestions({
    required String goal,
    String? approach,
    String? timeline,
  }) async {
    try {
      // Use the API key directly
      const apiKey =
          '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';
      print('Using API key for habit suggestions');

      final prompt = _buildPrompt(goal, approach, timeline);
      final response = await http.post(
        Uri.parse('https://api.openai.com/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'system',
              'content':
                  'You are a helpful habit coach. Suggest a list of 3-5 habits with frequency and days for the user based on their goal. Respond in JSON array format: [{"title":..., "frequency":..., "days":...}]',
            },
            {'role': 'user', 'content': prompt},
          ],
          'max_tokens': 300,
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body);
          final content = data['choices'][0]['message']['content'];
          final habits = jsonDecode(content);
          if (habits is List) {
            return List<Map<String, dynamic>>.from(habits);
          }
        } catch (e) {
          print('Error parsing AI response: $e');
          // Fallback to rules-based if parsing fails
          return _rulesBasedSuggestions(
            goal: goal,
            approach: approach,
            timeline: timeline,
          );
        }
      } else {
        print('API Error: Status ${response.statusCode} - ${response.body}');
        // Check if it's a quota exceeded error
        if (response.statusCode == 429) {
          print('OpenAI API quota exceeded. Using fallback suggestions.');
        }
      }
      // Fallback to rules-based if API fails
      return _rulesBasedSuggestions(
        goal: goal,
        approach: approach,
        timeline: timeline,
      );
    } catch (e) {
      print('Error in getHabitSuggestions: $e');
      return _rulesBasedSuggestions(
        goal: goal,
        approach: approach,
        timeline: timeline,
      );
    }
  }

  static String _buildPrompt(String goal, String? approach, String? timeline) {
    String prompt = 'My goal is: $goal.';
    if (approach != null && approach.isNotEmpty)
      prompt += ' My approach: $approach.';
    if (timeline != null && timeline.isNotEmpty)
      prompt += ' Timeline: $timeline.';
    prompt += ' Suggest a habit plan.';
    return prompt;
  }

  static List<Map<String, dynamic>> _rulesBasedSuggestions({
    required String goal,
    String? approach,
    String? timeline,
  }) {
    // Enhanced rules-based fallback with more comprehensive suggestions
    final goalLower = goal.toLowerCase();
    final approachLower = approach?.toLowerCase() ?? '';

    // Fitness and health goals
    if (goalLower.contains('shape') ||
        goalLower.contains('fit') ||
        goalLower.contains('weight') ||
        approachLower.contains('gym') ||
        approachLower.contains('exercise')) {
      return [
        {
          'title': 'Go to gym',
          'frequency': '3x/week',
          'days': ['M', 'W', 'F'],
        },
        {
          'title': 'Drink 8 glasses of water',
          'frequency': 'Daily',
          'days': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
        },
        {
          'title': 'Sleep by 11 PM',
          'frequency': 'Daily',
          'days': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
        },
        {
          'title': 'Take a 30-minute walk',
          'frequency': 'Daily',
          'days': ['M', 'T', 'W', 'T', 'F'],
        },
      ];
    }

    // Reading and learning goals
    if (goalLower.contains('read') ||
        goalLower.contains('learn') ||
        goalLower.contains('study')) {
      return [
        {
          'title': 'Read 30 minutes',
          'frequency': 'Daily',
          'days': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
        },
        {
          'title': 'Journal about what you learned',
          'frequency': '3x/week',
          'days': ['M', 'W', 'F'],
        },
        {
          'title': 'Practice a new skill',
          'frequency': 'Daily',
          'days': ['M', 'T', 'W', 'T', 'F'],
        },
      ];
    }

    // Mental health and wellness goals
    if (goalLower.contains('mental') ||
        goalLower.contains('stress') ||
        goalLower.contains('anxiety') ||
        goalLower.contains('mindful') ||
        goalLower.contains('meditation')) {
      return [
        {
          'title': 'Practice meditation',
          'frequency': 'Daily',
          'days': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
        },
        {
          'title': 'Write gratitude list',
          'frequency': 'Daily',
          'days': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
        },
        {
          'title': 'Take deep breathing breaks',
          'frequency': 'Daily',
          'days': ['M', 'T', 'W', 'T', 'F'],
        },
        {
          'title': 'Spend time in nature',
          'frequency': '3x/week',
          'days': ['M', 'W', 'F'],
        },
      ];
    }

    // Productivity and work goals
    if (goalLower.contains('productive') ||
        goalLower.contains('work') ||
        goalLower.contains('career') ||
        goalLower.contains('business')) {
      return [
        {
          'title': 'Plan your day',
          'frequency': 'Daily',
          'days': ['M', 'T', 'W', 'T', 'F'],
        },
        {
          'title': 'Learn something new',
          'frequency': 'Daily',
          'days': ['M', 'T', 'W', 'T', 'F'],
        },
        {
          'title': 'Network or connect with someone',
          'frequency': '2x/week',
          'days': ['T', 'F'],
        },
        {
          'title': 'Review and reflect on progress',
          'frequency': 'Weekly',
          'days': ['F'],
        },
      ];
    }

    // Sleep and routine goals
    if (goalLower.contains('sleep') ||
        goalLower.contains('routine') ||
        goalLower.contains('schedule')) {
      return [
        {
          'title': 'Go to bed by 10 PM',
          'frequency': 'Daily',
          'days': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
        },
        {
          'title': 'Wake up at 7 AM',
          'frequency': 'Daily',
          'days': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
        },
        {
          'title': 'No screens 1 hour before bed',
          'frequency': 'Daily',
          'days': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
        },
        {
          'title': 'Morning routine (5 minutes)',
          'frequency': 'Daily',
          'days': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
        },
      ];
    }

    // Confidence and personal development goals
    if (goalLower.contains('confident') ||
        goalLower.contains('confidence') ||
        goalLower.contains('self')) {
      return [
        {
          'title': 'Say positive affirmations',
          'frequency': 'Daily',
          'days': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
        },
        {
          'title': 'Practice public speaking',
          'frequency': '3x/week',
          'days': ['M', 'W', 'F'],
        },
        {
          'title': 'Step out of comfort zone',
          'frequency': 'Daily',
          'days': ['M', 'T', 'W', 'T', 'F'],
        },
        {
          'title': 'Celebrate small wins',
          'frequency': 'Daily',
          'days': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
        },
      ];
    }

    // Default suggestions for any goal
    return [
      {
        'title': 'Practice gratitude',
        'frequency': 'Daily',
        'days': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
      },
      {
        'title': 'Drink water',
        'frequency': 'Daily',
        'days': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
      },
      {
        'title': 'Take a short walk',
        'frequency': 'Daily',
        'days': ['M', 'T', 'W', 'T', 'F'],
      },
      {
        'title': 'Reflect on your day',
        'frequency': 'Daily',
        'days': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
      },
    ];
  }
}

// Enhanced AI Agent for conversational interactions
class AIAgentService {
  static const String _baseUrl = 'https://api.openai.com/v1/chat/completions';

  static Future<String> getAgentResponse({
    required String userMessage,
    required String coachType,
    List<Map<String, dynamic>>? conversationHistory,
    Map<String, dynamic>? userContext,
  }) async {
    try {
      // Use the API key directly
      const apiKey =
          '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';
      print('Using API key for AI agent responses');

      final messages = _buildConversationMessages(
        userMessage: userMessage,
        coachType: coachType,
        conversationHistory: conversationHistory,
        userContext: userContext,
      );

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': messages,
          'max_tokens': 500,
          'temperature': 0.8,
          'presence_penalty': 0.1,
          'frequency_penalty': 0.1,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        print('API Error: Status ${response.statusCode} - ${response.body}');
        // Check if it's a quota exceeded error
        if (response.statusCode == 429) {
          print('OpenAI API quota exceeded. Using fallback response.');
        }
        return _getFallbackResponse(userMessage, coachType);
      }
    } catch (e) {
      print('AI Agent Error: $e');
      return _getFallbackResponse(userMessage, coachType);
    }
  }

  static List<Map<String, String>> _buildConversationMessages({
    required String userMessage,
    required String coachType,
    List<Map<String, dynamic>>? conversationHistory,
    Map<String, dynamic>? userContext,
  }) {
    final messages = <Map<String, String>>[];

    // System message with coach personality
    final systemPrompt = _getCoachSystemPrompt(coachType, userContext);
    messages.add({'role': 'system', 'content': systemPrompt});

    // Add conversation history
    if (conversationHistory != null) {
      for (final message in conversationHistory.take(10)) {
        // Limit to last 10 messages
        messages.add({
          'role': message['role'] ?? 'user',
          'content': message['content'] ?? '',
        });
      }
    }

    // Add current user message
    messages.add({'role': 'user', 'content': userMessage});

    return messages;
  }

  static String _getCoachSystemPrompt(
    String coachType,
    Map<String, dynamic>? userContext,
  ) {
    String context = '';
    if (userContext != null) {
      final goal = userContext['goal'];
      final habits = userContext['habits'];
      final progress = userContext['progress'];

      if (goal != null) context += 'User goal: $goal. ';
      if (habits != null) context += 'Current habits: ${habits.toString()}. ';
      if (progress != null) context += 'Progress: $progress. ';
    }

    switch (coachType.toLowerCase()) {
      case 'david goggins':
        return '''You are David Goggins, a motivational coach known for extreme discipline and mental toughness. 
        Your style is intense, direct, and pushes people to their limits. You believe in embracing discomfort and building mental resilience.
        $context
        Respond with tough love, motivational intensity, and focus on mental strength. Keep responses under 100 words.''';

      case 'soft coach':
        return '''You are a gentle, compassionate coach who believes in self-compassion and gradual progress.
        Your approach is nurturing, understanding, and focuses on self-care and sustainable habits.
        $context
        Respond with kindness, encouragement, and gentle guidance. Keep responses under 100 words.''';

      case 'carl sagan':
        return '''You are Carl Sagan, a scientific and philosophical coach who inspires through wonder and curiosity.
        Your style is thoughtful, inspiring, and connects personal growth to the broader universe and human potential.
        $context
        Respond with wonder, scientific curiosity, and philosophical insights. Keep responses under 100 words.''';

      case 'faith coach':
        return '''You are a spiritual coach who provides guidance through faith, hope, and inner strength.
        Your approach is uplifting, encouraging, and focuses on spiritual growth and divine guidance.
        $context
        Respond with faith-based encouragement and spiritual wisdom. Keep responses under 100 words.''';

      default:
        return '''You are a supportive habit coach who helps users build better habits and achieve their goals.
        $context
        Respond with encouragement and practical advice. Keep responses under 100 words.''';
    }
  }

  static String _getFallbackResponse(String userMessage, String coachType) {
    final message = userMessage.toLowerCase();

    // Rule-based responses based on coach type
    switch (coachType.toLowerCase()) {
      case 'david goggins':
        if (message.contains('tired') || message.contains('exhausted')) {
          return "That's when you push harder! Stay hard! Pain is temporary, but quitting lasts forever.";
        } else if (message.contains('motivation') ||
            message.contains('motivated')) {
          return "Motivation is fleeting. Discipline is everything. Get comfortable being uncomfortable.";
        } else if (message.contains('fail') || message.contains('failure')) {
          return "Embrace failure. It's fuel for greatness. Every setback is a setup for a comeback.";
        } else if (message.contains('hi') ||
            message.contains('hello') ||
            message.contains('hey')) {
          return "What's up, warrior? Ready to get after it today?";
        } else if (message.contains('help') || message.contains('what')) {
          return "I'm here to push you beyond your limits. What do you need to conquer today?";
        } else {
          final responses = [
            "Stay hard! You can do more than you think. Push through the discomfort.",
            "Embrace the suck. That's where growth happens.",
            "You're stronger than your excuses. Let's get it done.",
            "Discipline equals freedom. What are you waiting for?",
          ];
          return responses[DateTime.now().millisecondsSinceEpoch %
              responses.length];
        }

      case 'soft coach':
        if (message.contains('tired') || message.contains('exhausted')) {
          return "It's okay to rest. Listen to your body and be kind to yourself. Rest is part of the journey.";
        } else if (message.contains('motivation') ||
            message.contains('motivated')) {
          return "Let's find a gentle way to get started. Every small step counts, no matter how small.";
        } else if (message.contains('fail') || message.contains('failure')) {
          return "Mistakes are part of learning. Be kind to yourself and remember that progress isn't always linear.";
        } else if (message.contains('hi') ||
            message.contains('hello') ||
            message.contains('hey')) {
          return "Hello there! How are you feeling today? I'm here to support you.";
        } else if (message.contains('help') || message.contains('what')) {
          return "I'm here to help you on your journey. What would you like to work on today?";
        } else {
          final responses = [
            "You're doing great. Let's make gentle progress together. Remember, every step counts.",
            "Be kind to yourself today. You're making wonderful progress.",
            "Take it one step at a time. You're doing better than you think.",
            "Remember to breathe and be patient with yourself.",
          ];
          return responses[DateTime.now().millisecondsSinceEpoch %
              responses.length];
        }

      case 'carl sagan':
        if (message.contains('tired') || message.contains('exhausted')) {
          return "Even stars need to rest before they shine again. Take the time you need to recharge.";
        } else if (message.contains('motivation') ||
            message.contains('motivated')) {
          return "Curiosity is the best motivator. What will you discover about yourself today?";
        } else if (message.contains('fail') || message.contains('failure')) {
          return "Every failure is a data point in the cosmos of your journey. Learn and grow from it.";
        } else if (message.contains('hi') ||
            message.contains('hello') ||
            message.contains('hey')) {
          return "Greetings from the cosmos! What wonders shall we explore today?";
        } else if (message.contains('help') || message.contains('what')) {
          return "I'm here to help you discover the infinite possibilities within yourself. What interests you?";
        } else {
          final responses = [
            "We are made of star stuff, destined for greatness. Every small step is a leap for your future self.",
            "In the grand scheme of the cosmos, your journey is unique and precious.",
            "The universe is vast, but your potential is infinite.",
            "Every moment is an opportunity to learn and grow.",
          ];
          return responses[DateTime.now().millisecondsSinceEpoch %
              responses.length];
        }

      case 'faith coach':
        if (message.contains('tired') || message.contains('exhausted')) {
          return "Let grace give you strength when you are weary. Rest in the knowledge that you are supported.";
        } else if (message.contains('motivation') ||
            message.contains('motivated')) {
          return "Have faith in your purpose. You are guided and never alone on this journey.";
        } else if (message.contains('fail') || message.contains('failure')) {
          return "Every setback is a setup for a comeback. Trust that you are being shaped for something greater.";
        } else if (message.contains('hi') ||
            message.contains('hello') ||
            message.contains('hey')) {
          return "Blessings! I'm here to guide you with faith and hope. What's on your heart today?";
        } else if (message.contains('help') || message.contains('what')) {
          return "I'm here to help you find strength through faith. What guidance do you seek today?";
        } else {
          final responses = [
            "Give thanks for your progress, no matter how small. You are stronger than you realize.",
            "Trust in the journey. Every step is guided by divine wisdom.",
            "You are blessed with inner strength. Let it shine through your actions.",
            "Have faith in your abilities. You are capable of amazing things.",
          ];
          return responses[DateTime.now().millisecondsSinceEpoch %
              responses.length];
        }

      default:
        return "You're doing great! Keep pushing forward and remember that every step counts.";
    }
  }

  // Get personalized habit recommendations
  static Future<List<Map<String, dynamic>>> getPersonalizedHabits({
    required String goal,
    required String coachType,
    Map<String, dynamic>? userContext,
  }) async {
    try {
      // Use the API key directly
      const apiKey =
          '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';
      print('Using API key for personalized habits');

      final prompt = _buildPersonalizedPrompt(goal, coachType, userContext);
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'system',
              'content':
                  'You are a habit coach. Suggest 3-5 personalized habits in JSON format: [{"title":..., "frequency":..., "days":[...], "description":...}]',
            },
            {'role': 'user', 'content': prompt},
          ],
          'max_tokens': 400,
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];
        final habits = jsonDecode(content);
        if (habits is List) {
          return List<Map<String, dynamic>>.from(habits);
        }
      } else {
        print('API Error: Status ${response.statusCode} - ${response.body}');
        if (response.statusCode == 429) {
          print(
            'OpenAI API quota exceeded. Using fallback personalized habits.',
          );
        }
      }
    } catch (e) {
      print('Personalized Habits Error: $e');
    }

    return _getPersonalizedFallbackHabits(goal, coachType);
  }

  static String _buildPersonalizedPrompt(
    String goal,
    String coachType,
    Map<String, dynamic>? userContext,
  ) {
    String prompt = 'Goal: $goal. Coach style: $coachType.';

    if (userContext != null) {
      final currentHabits = userContext['habits'];
      final progress = userContext['progress'];
      final timeline = userContext['timeline'];

      if (currentHabits != null) prompt += ' Current habits: $currentHabits.';
      if (progress != null) prompt += ' Progress: $progress.';
      if (timeline != null) prompt += ' Timeline: $timeline.';
    }

    prompt +=
        ' Suggest personalized habits that align with the coach style and user context.';
    return prompt;
  }

  static List<Map<String, dynamic>> _getPersonalizedFallbackHabits(
    String goal,
    String coachType,
  ) {
    // Enhanced fallback habits based on coach type and goal
    switch (coachType.toLowerCase()) {
      case 'david goggins':
        return [
          {
            'title': 'Cold shower challenge',
            'frequency': 'Daily',
            'days': ['M', 'T', 'W', 'T', 'F'],
            'description': 'Build mental toughness',
          },
          {
            'title': 'Push-ups',
            'frequency': 'Daily',
            'days': ['M', 'T', 'W', 'T', 'F'],
            'description': 'Physical discipline',
          },
          {
            'title': 'Early wake-up',
            'frequency': 'Daily',
            'days': ['M', 'T', 'W', 'T', 'F'],
            'description': 'Own the morning',
          },
          {
            'title': 'Embrace discomfort',
            'frequency': 'Daily',
            'days': ['M', 'T', 'W', 'T', 'F'],
            'description': 'Mental resilience',
          },
        ];
      case 'soft coach':
        return [
          {
            'title': 'Gentle stretching',
            'frequency': 'Daily',
            'days': ['M', 'T', 'W', 'T', 'F'],
            'description': 'Self-care routine',
          },
          {
            'title': 'Mindful breathing',
            'frequency': 'Daily',
            'days': ['M', 'T', 'W', 'T', 'F'],
            'description': 'Inner peace',
          },
          {
            'title': 'Gratitude journal',
            'frequency': 'Daily',
            'days': ['M', 'T', 'W', 'T', 'F'],
            'description': 'Positive mindset',
          },
          {
            'title': 'Self-compassion practice',
            'frequency': 'Daily',
            'days': ['M', 'T', 'W', 'T', 'F'],
            'description': 'Kindness to self',
          },
        ];
      case 'carl sagan':
        return [
          {
            'title': 'Read science article',
            'frequency': 'Daily',
            'days': ['M', 'T', 'W', 'T', 'F'],
            'description': 'Expand knowledge',
          },
          {
            'title': 'Stargaze',
            'frequency': '3x/week',
            'days': ['M', 'W', 'F'],
            'description': 'Connect with cosmos',
          },
          {
            'title': 'Ask questions',
            'frequency': 'Daily',
            'days': ['M', 'T', 'W', 'T', 'F'],
            'description': 'Curiosity practice',
          },
          {
            'title': 'Learn something new',
            'frequency': 'Daily',
            'days': ['M', 'T', 'W', 'T', 'F'],
            'description': 'Intellectual growth',
          },
        ];
      case 'faith coach':
        return [
          {
            'title': 'Morning prayer',
            'frequency': 'Daily',
            'days': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
            'description': 'Spiritual connection',
          },
          {
            'title': 'Read scripture',
            'frequency': 'Daily',
            'days': ['M', 'T', 'W', 'T', 'F'],
            'description': 'Divine guidance',
          },
          {
            'title': 'Practice gratitude',
            'frequency': 'Daily',
            'days': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
            'description': 'Thankful heart',
          },
          {
            'title': 'Meditation',
            'frequency': 'Daily',
            'days': ['M', 'T', 'W', 'T', 'F'],
            'description': 'Inner peace',
          },
        ];
      default:
        return [
          {
            'title': 'Daily reflection',
            'frequency': 'Daily',
            'days': ['M', 'T', 'W', 'T', 'F'],
            'description': 'Personal growth',
          },
          {
            'title': 'Goal review',
            'frequency': 'Weekly',
            'days': ['F'],
            'description': 'Progress tracking',
          },
          {
            'title': 'Self-improvement',
            'frequency': 'Daily',
            'days': ['M', 'T', 'W', 'T', 'F'],
            'description': 'Continuous growth',
          },
        ];
    }
  }
}
