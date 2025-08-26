import 'dart:async';
import 'package:flutter/material.dart';

class OverdueTimer extends StatefulWidget {
  const OverdueTimer({super.key});

  @override
  _OverdueTimerState createState() => _OverdueTimerState();
}

class _OverdueTimerState extends State<OverdueTimer> {
  late Timer _timer;
  late Duration _timeLeft;

  DateTime get _midnight {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1); // tomorrow at 00:00
  }

  @override
  void initState() {
    super.initState();
    _timeLeft = _midnight.difference(DateTime.now());

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final diff = _midnight.difference(DateTime.now());
      if (diff.isNegative) {
        timer.cancel();
      }
      setState(() {
        _timeLeft = diff;
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    final hours = twoDigits(d.inHours);
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    return "$hours:$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (_timeLeft.inHours < 15) ...[
          const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 15),
          const SizedBox(width: 6),
          Text(
            'Streak Expires: ${_timeLeft.isNegative ? "Expired" : _formatDuration(_timeLeft)}',
            style: const TextStyle(color: Colors.red),
          ),
        ],
      ],
    );
  }
}
