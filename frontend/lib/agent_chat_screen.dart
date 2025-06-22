import 'package:flutter/material.dart';
import '../base.dart';

class AgentChatScreen extends StatelessWidget {
  final String coachName;

  const AgentChatScreen({super.key, required this.coachName});

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      showAppBar: true,
      title: "Chat with $coachName",
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Speech bubble message above avatar
              Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(16),
                constraints: const BoxConstraints(maxWidth: 300),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text(
                  "You’ve got this! Let’s make a plan you’ll stick with.",
                  style: TextStyle(
                    fontSize: 26,
                    fontStyle: FontStyle.italic,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              // Centered avatar
              const CircleAvatar(
                radius: 120,
                backgroundImage: AssetImage('assets/ai_avatar.png'),
              ),

              const SizedBox(height: 30),

              // Quick reply buttons centered horizontally
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 30,
                runSpacing: 16,
                children: [
                  _quickReply("Sure!"),
                  _quickReply("Not today"),
                  _quickReply("Can we adjust?"),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _quickReply(String text) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 32),
        backgroundColor: const Color(0xFF9B8AFB),
        foregroundColor: Colors.white,
        
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      onPressed: () {
        // TODO: Trigger chat logic or update UI
      },
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 20,
        
        ),
      ),
    );
  }
}
