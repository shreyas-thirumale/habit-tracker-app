import 'package:flutter/material.dart';

class PasswordHint extends StatelessWidget {
  const PasswordHint({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 6, left: 6),
      child: Text(
        'Password must be at least 8 characters with 1 uppercase letter and 1 special character',
        style: TextStyle(fontSize: 12, color: Colors.grey),
      ),
    );
  }
}
