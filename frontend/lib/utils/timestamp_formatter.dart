import 'package:intl/intl.dart';

class TimestampFormatter {
  static String formatMessageTime(int timestamp) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(dateTime.year, dateTime.month, dateTime.day);
    
    // If message is from today, show only time
    if (messageDate == today) {
      return DateFormat('h:mm a').format(dateTime);
    }
    
    // If message is from yesterday, show "Yesterday" and time
    if (messageDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday ${DateFormat('h:mm a').format(dateTime)}';
    }
    
    // If message is from this week, show day name and time
    if (dateTime.isAfter(now.subtract(const Duration(days: 7)))) {
      return '${DateFormat('E').format(dateTime)} ${DateFormat('h:mm a').format(dateTime)}';
    }
    
    // If message is older, show date and time
    return DateFormat('MMM d, h:mm a').format(dateTime);
  }
  
  static String formatTimeOnly(int timestamp) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return DateFormat('h:mm a').format(dateTime);
  }
  
  static String formatDateOnly(int timestamp) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return DateFormat('MMM d, y').format(dateTime);
  }

  static String formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '${weeks}w ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '${months}mo ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return '${years}y ago';
    }
  }
}
