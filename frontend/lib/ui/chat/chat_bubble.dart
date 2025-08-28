/// Simple chat bubble used for conversations.
import 'package:flutter/material.dart';

/// A message bubble with alignment for mine/theirs.
class ChatBubble extends StatelessWidget {
  /// Message text.
  final String text;

  /// True if the message is from the current user.
  final bool isMine;

  /// Optional timestamp.
  final DateTime? time;

  const ChatBubble({
    super.key,
    required this.text,
    required this.isMine,
    this.time,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bubbleColor = isMine
        ? theme.colorScheme.primary
        : theme.colorScheme.surfaceVariant;
    final textColor = isMine
        ? theme.colorScheme.onPrimary
        : theme.colorScheme.onSurfaceVariant;

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment:
              isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(text, style: theme.textTheme.bodyMedium?.copyWith(color: textColor)),
            if (time != null) ...[
              const SizedBox(height: 4),
              Text(
                _format(time!),
                style: theme.textTheme.labelSmall?.copyWith(color: textColor.withOpacity(0.8)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _format(DateTime t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}


