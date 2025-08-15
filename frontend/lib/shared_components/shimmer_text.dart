import 'package:flutter/material.dart';
import 'dart:math' as math;

class ShimmerText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final Duration duration;

  const ShimmerText({
    Key? key,
    required this.text,
    this.style,
    this.duration = const Duration(seconds: 2),
  }) : super(key: key);

  @override
  State<ShimmerText> createState() => _ShimmerTextState();
}

class _ShimmerTextState extends State<ShimmerText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this)
      ..repeat();
    _animation = Tween<double>(begin: -1.0, end: 2.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final parts = _splitText(widget.text);

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: parts.map((part) {
            if (part.isEmoji) {
              return Text(
                part.text,
                style:
                    widget.style ??
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              );
            } else {
              return Stack(
                children: [
                  Text(
                    part.text,
                    style:
                        (widget.style ??
                                const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ))
                            .copyWith(color: Colors.black87),
                  ),
                  // Shimmer effect text
                  ShaderMask(
                    shaderCallback: (bounds) {
                      return LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color.fromRGBO(180, 170, 230, 1.0),
                          Color.fromRGBO(150, 135, 220, 1.0),
                          Color.fromRGBO(120, 106, 214, 1.0),
                          Color.fromRGBO(100, 90, 200, 1.0),
                          Color.fromRGBO(120, 106, 214, 1.0),
                          Color.fromRGBO(150, 135, 220, 1.0),
                          Color.fromRGBO(180, 170, 230, 1.0),
                        ],
                        stops: [
                          0.0,
                          math.max(0.0, _animation.value - 0.4),
                          math.max(0.0, _animation.value - 0.2),
                          _animation.value,
                          math.min(1.0, _animation.value + 0.2),
                          math.min(1.0, _animation.value + 0.4),
                          1.0,
                        ],
                      ).createShader(bounds);
                    },
                    child: Text(
                      part.text,
                      style:
                          (widget.style ??
                                  const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ))
                              .copyWith(
                                color: Colors.white, // Required for ShaderMask
                              ),
                    ),
                  ),
                ],
              );
            }
          }).toList(),
        );
      },
    );
  }

  List<_TextPart> _splitText(String text) {
    final List<_TextPart> parts = [];
    final RegExp emojiRegex = RegExp('🍪', unicode: true);

    int lastIndex = 0;
    for (final match in emojiRegex.allMatches(text)) {
      // Add text before emoji
      if (match.start > lastIndex) {
        parts.add(
          _TextPart(
            text: text.substring(lastIndex, match.start),
            isEmoji: false,
          ),
        );
      }

      // Add emoji
      parts.add(_TextPart(text: match.group(0)!, isEmoji: true));

      lastIndex = match.end;
    }

    // Add remaining text after last emoji
    if (lastIndex < text.length) {
      parts.add(_TextPart(text: text.substring(lastIndex), isEmoji: false));
    }

    return parts;
  }
}

class _TextPart {
  final String text;
  final bool isEmoji;

  _TextPart({required this.text, required this.isEmoji});
}
