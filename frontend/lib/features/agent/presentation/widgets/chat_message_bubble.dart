import 'package:flutter/material.dart';
import 'package:frontend/utils/timestamp_formatter.dart';

class ChatMessageBubble extends StatelessWidget {
  final Map<String, dynamic> message;

  const ChatMessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message['role'] == 'user';
    final isTyping = message['isTyping'] == true;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Column(
          crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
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
                      message['content'] ?? message['text'] ?? '',
                      style: TextStyle(
                        color: isUser
                            ? const Color.fromARGB(255, 255, 255, 255)
                            : Colors.black87,
                        fontSize: 16,
                      ),
                    ),
            ),
            if (!isTyping && message['timestamp'] != null)
              Padding(
                padding: EdgeInsets.only(
                  top: 4,
                  left: isUser ? 0 : 8,
                  right: isUser ? 8 : 0,
                ),
                child: Semantics(
                  label: 'Message sent at ${TimestampFormatter.formatTimeOnly(message['timestamp'])}',
                  child: Text(
                    TimestampFormatter.formatTimeOnly(
                      message['timestamp'],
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
  }
}

