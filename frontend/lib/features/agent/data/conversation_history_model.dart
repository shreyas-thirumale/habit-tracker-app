class ConversationHistoryEntry {
  final String id;
  final String coachName;
  final DateTime lastMessageTime;
  final String lastMessagePreview;
  final int messageCount;
  final String coachEmoji;

  ConversationHistoryEntry({
    required this.id,
    required this.coachName,
    required this.lastMessageTime,
    required this.lastMessagePreview,
    required this.messageCount,
    required this.coachEmoji,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'coachName': coachName,
      'lastMessageTime': lastMessageTime.millisecondsSinceEpoch,
      'lastMessagePreview': lastMessagePreview,
      'messageCount': messageCount,
      'coachEmoji': coachEmoji,
    };
  }

  factory ConversationHistoryEntry.fromJson(Map<String, dynamic> json) {
    return ConversationHistoryEntry(
      id: json['id'] as String,
      coachName: json['coachName'] as String,
      lastMessageTime: DateTime.fromMillisecondsSinceEpoch(json['lastMessageTime'] as int),
      lastMessagePreview: json['lastMessagePreview'] as String,
      messageCount: json['messageCount'] as int,
      coachEmoji: json['coachEmoji'] as String,
    );
  }

  ConversationHistoryEntry copyWith({
    String? id,
    String? coachName,
    DateTime? lastMessageTime,
    String? lastMessagePreview,
    int? messageCount,
    String? coachEmoji,
  }) {
    return ConversationHistoryEntry(
      id: id ?? this.id,
      coachName: coachName ?? this.coachName,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      lastMessagePreview: lastMessagePreview ?? this.lastMessagePreview,
      messageCount: messageCount ?? this.messageCount,
      coachEmoji: coachEmoji ?? this.coachEmoji,
    );
  }
}
