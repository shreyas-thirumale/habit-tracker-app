import 'package:flutter/material.dart';

class MockData {
  // Coach Personas
  static final List<Map<String, dynamic>> coaches = [
    {
      'id': 1,
      'name': 'David Goggins',
      'quote': "Make sure they're terrified of you.",
      'icon': Icons.fitness_center,
    },
    {
      'id': 2,
      'name': 'Soft Coach',
      'quote': "Take a breath. You've got this.",
      'icon': Icons.spa_outlined,
    },
    {
      'id': 3,
      'name': 'Carl Sagan',
      'quote': "Somewhere, something incredible...",
      'icon': Icons.travel_explore,
    },
    {
      'id': 4,
      'name': 'Faith Coach',
      'quote': "Let yourself be guided by grace.",
      'icon': Icons.lightbulb_outline,
    },
  ];

  // Default Habits
  static final List<Map<String, dynamic>> defaultHabits = [
    {
      'id': 1,
      'title': 'Morning Exercise',
      'description': '30 minutes of cardio or strength training',
      'icon': Icons.fitness_center,
      'color': Colors.blue,
      'category': 'Health',
      'difficulty': 'Medium',
      'timeRequired': '30 minutes',
    },
    {
      'id': 2,
      'title': 'Read 30 Minutes',
      'description': 'Read a book or educational content',
      'icon': Icons.book,
      'color': Colors.green,
      'category': 'Learning',
      'difficulty': 'Easy',
      'timeRequired': '30 minutes',
    },
    {
      'id': 3,
      'title': 'Drink 8 Glasses of Water',
      'description': 'Stay hydrated throughout the day',
      'icon': Icons.water_drop,
      'color': Colors.cyan,
      'category': 'Health',
      'difficulty': 'Easy',
      'timeRequired': 'Throughout day',
    },
    {
      'id': 4,
      'title': 'Meditate',
      'description': '10 minutes of mindfulness practice',
      'icon': Icons.self_improvement,
      'color': Colors.purple,
      'category': 'Mental Health',
      'difficulty': 'Medium',
      'timeRequired': '10 minutes',
    },
    {
      'id': 5,
      'title': 'Journal',
      'description': 'Write about your day and goals',
      'icon': Icons.edit_note,
      'color': Colors.orange,
      'category': 'Self-Reflection',
      'difficulty': 'Easy',
      'timeRequired': '15 minutes',
    },
    {
      'id': 6,
      'title': 'No Social Media After 9 PM',
      'description': 'Digital detox for better sleep',
      'icon': Icons.phone_android,
      'color': Colors.red,
      'category': 'Digital Wellness',
      'difficulty': 'Hard',
      'timeRequired': 'Ongoing',
    },
    {
      'id': 7,
      'title': 'Practice Gratitude',
      'description': 'Write down 3 things you\'re grateful for',
      'icon': Icons.favorite_border,
      'color': Colors.pink,
      'category': 'Mental Health',
      'difficulty': 'Easy',
      'timeRequired': '5 minutes',
    },
    {
      'id': 8,
      'title': 'Learn Something New',
      'description': 'Spend time learning a new skill or topic',
      'icon': Icons.school,
      'color': Colors.indigo,
      'category': 'Learning',
      'difficulty': 'Medium',
      'timeRequired': '20 minutes',
    },
  ];

  // Agent Messages (for future chat feature)
  static final List<Map<String, dynamic>> agentMessages = [
    {
      'id': 1,
      'type': 'welcome',
      'message': 'Welcome to your habit journey! I\'m here to help you build lasting positive habits.',
      'sender': 'agent',
      'timestamp': DateTime.now(),
    },
    {
      'id': 2,
      'type': 'motivation',
      'message': 'Remember, consistency beats perfection. Every small step counts!',
      'sender': 'agent',
      'timestamp': DateTime.now(),
    },
    {
      'id': 3,
      'type': 'reminder',
      'message': 'Don\'t forget to check off your completed habits today!',
      'sender': 'agent',
      'timestamp': DateTime.now(),
    },
  ];

  // Goal Categories
  static final List<String> goalCategories = [
    'Health & Fitness',
    'Learning & Education',
    'Mental Health',
    'Productivity',
    'Relationships',
    'Financial',
    'Creative',
    'Spiritual',
  ];

  // Habit Categories
  static final List<String> habitCategories = [
    'Health',
    'Learning',
    'Mental Health',
    'Self-Reflection',
    'Digital Wellness',
    'Productivity',
    'Social',
    'Creative',
  ];

  // Difficulty Levels
  static final List<String> difficultyLevels = [
    'Easy',
    'Medium',
    'Hard',
    'Expert',
  ];

  // Time Requirements
  static final List<String> timeRequirements = [
    '5 minutes',
    '10 minutes',
    '15 minutes',
    '20 minutes',
    '30 minutes',
    '1 hour',
    'Throughout day',
    'Ongoing',
  ];
} 