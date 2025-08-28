import 'package:flutter/material.dart';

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
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parts = _splitText(widget.text);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: parts.map((part) {
            if (part.isEmoji) {
              // Static cookie emoji
              return Text(
                part.text,
                style:
                    widget.style ??
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              );
            } else {
              // Shimmer text
              final gradient = LinearGradient(
                begin: Alignment(-1.0 + 2.0 * _controller.value, 0),
                end: Alignment(0.0 + 2.0 * _controller.value, 0),
                colors: const [
                  Color.fromRGBO(160, 150, 230, 1), // soft lavender
                  Color.fromRGBO(145, 135, 220, 1), // muted periwinkle
                  Color.fromRGBO(130, 120, 210, 1), // calm violet
                  Color.fromRGBO(120, 110, 200, 1), // soft indigo
                  Color.fromRGBO(130, 120, 210, 1), // back to violet
                  Color.fromRGBO(145, 135, 220, 1), // periwinkle
                  Color.fromRGBO(160, 150, 230, 1), // lavender
                ],
                stops: const [0.0, 0.16, 0.32, 0.48, 0.64, 0.8, 1.0],
                tileMode: TileMode.mirror,
              );

              return ShaderMask(
                shaderCallback: (bounds) => gradient.createShader(
                  Rect.fromLTWH(0, 0, bounds.width, bounds.height),
                ),
                child: Text(
                  part.text,
                  style:
                      (widget.style ??
                              const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ))
                          .copyWith(color: Colors.white),
                ),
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
      if (match.start > lastIndex) {
        parts.add(
          _TextPart(
            text: text.substring(lastIndex, match.start),
            isEmoji: false,
          ),
        );
      }
      parts.add(_TextPart(text: match.group(0)!, isEmoji: true));
      lastIndex = match.end;
    }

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
