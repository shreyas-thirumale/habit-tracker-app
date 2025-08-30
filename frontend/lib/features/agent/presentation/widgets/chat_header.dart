import 'package:flutter/material.dart';

class ChatHeader extends StatelessWidget {
  final String currentCoachName;
  final Map<String, String> availableCoaches;
  final Function(String?) onCoachChanged;
  final Function() onMenuPressed;

  const ChatHeader({
    super.key,
    required this.currentCoachName,
    required this.availableCoaches,
    required this.onCoachChanged,
    required this.onMenuPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      width: double.infinity,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          DropdownButton<String>(
            focusColor: Colors.transparent,
            value: currentCoachName,
            menuWidth: 200,
            isExpanded: false,
            underline: Container(
              height: 1,
              width: 20,
              color: const Color.fromARGB(108, 158, 158, 158),
            ),
            items: availableCoaches.keys.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(
                  '$value ${availableCoaches[value]}!',
                  style: const TextStyle(fontSize: 18),
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: onCoachChanged,
          ),
          TextButton(
            onPressed: onMenuPressed,
            child: const Align(
              alignment: Alignment.center,
              child: Text(
                "...",
                style: TextStyle(
                  fontSize: 20,
                  color: Color.fromARGB(255, 56, 55, 58),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
