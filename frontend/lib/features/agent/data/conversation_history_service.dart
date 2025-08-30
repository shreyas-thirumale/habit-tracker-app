import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:frontend/features/agent/data/conversation_history_model.dart';

class ConversationHistoryService {
  static const String _historyKey = 'conversation_history';
  static const String _conversationPrefix = 'agent_conversation_';

  // Get all conversation history entries
  static Future<List<ConversationHistoryEntry>> getConversationHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyData = prefs.getString(_historyKey);
      
      if (historyData == null) return [];
      
      final List<dynamic> jsonList = jsonDecode(historyData);
      return jsonList
          .map((json) => ConversationHistoryEntry.fromJson(json))
          .toList()
        ..sort((a, b) => b.lastMessageTime.compareTo(a.lastMessageTime));
    } catch (e) {
      print('Error loading conversation history: $e');
      return [];
    }
  }

  // Save conversation history entry
  static Future<void> saveConversationHistoryEntry(ConversationHistoryEntry entry) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final history = await getConversationHistory();
      
      // Remove existing entry with same ID if it exists
      history.removeWhere((item) => item.id == entry.id);
      
      // Add new entry
      history.add(entry);
      
      // Sort by last message time (newest first)
      history.sort((a, b) => b.lastMessageTime.compareTo(a.lastMessageTime));
      
      // Save updated history
      final historyData = jsonEncode(history.map((e) => e.toJson()).toList());
      await prefs.setString(_historyKey, historyData);
    } catch (e) {
      print('Error saving conversation history entry: $e');
    }
  }

  // Update conversation history when new messages are added
  static Future<void> updateConversationHistory({
    required String coachName,
    required String lastMessage,
    required int messageCount,
    required String coachEmoji,
  }) async {
    try {
      final conversationId = '${_conversationPrefix}${coachName.replaceAll(' ', '_')}';
      
      final entry = ConversationHistoryEntry(
        id: conversationId,
        coachName: coachName,
        lastMessageTime: DateTime.now(),
        lastMessagePreview: _truncateMessage(lastMessage),
        messageCount: messageCount,
        coachEmoji: coachEmoji,
      );
      
      await saveConversationHistoryEntry(entry);
    } catch (e) {
      print('Error updating conversation history: $e');
    }
  }

  // Delete a conversation from history
  static Future<void> deleteConversation(String conversationId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final history = await getConversationHistory();
      
      // Remove from history
      history.removeWhere((item) => item.id == conversationId);
      
      // Save updated history
      final historyData = jsonEncode(history.map((e) => e.toJson()).toList());
      await prefs.setString(_historyKey, historyData);
      
      // Also delete the actual conversation data
      await prefs.remove(conversationId);
    } catch (e) {
      print('Error deleting conversation: $e');
    }
  }

  // Clear all conversation history
  static Future<void> clearAllHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Get all conversation IDs
      final history = await getConversationHistory();
      final conversationIds = history.map((e) => e.id).toList();
      
      // Remove all conversation data
      for (final id in conversationIds) {
        await prefs.remove(id);
      }
      
      // Clear history metadata
      await prefs.remove(_historyKey);
    } catch (e) {
      print('Error clearing conversation history: $e');
    }
  }

  // Get conversation data by ID
  static Future<List<Map<String, dynamic>>?> getConversationData(String conversationId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final conversationData = prefs.getString(conversationId);
      
      if (conversationData == null) return null;
      
      final List<dynamic> jsonList = jsonDecode(conversationData);
      return jsonList.map((json) => Map<String, dynamic>.from(json)).toList();
    } catch (e) {
      print('Error loading conversation data: $e');
      return null;
    }
  }

  // Save conversation data
  static Future<void> saveConversationData(String conversationId, List<Map<String, dynamic>> messages) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final conversationData = jsonEncode(messages);
      await prefs.setString(conversationId, conversationData);
    } catch (e) {
      print('Error saving conversation data: $e');
    }
  }

  // Helper method to truncate long messages for preview
  static String _truncateMessage(String message) {
    if (message.length <= 50) return message;
    return '${message.substring(0, 47)}...';
  }

  // Get conversation ID for a coach
  static String getConversationId(String coachName) {
    return '${_conversationPrefix}${coachName.replaceAll(' ', '_')}';
  }
}
