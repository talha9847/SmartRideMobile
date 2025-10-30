import 'package:flutter/material.dart';

// --- In lib/features/chat/view/chat_list_screen.dart (Placeholder) ---
class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 20),
            Text(
              'Real-time Chat Feature',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const Text(
              '// TODO: Implement chat list using WebSockets or Firebase.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
