import 'package:flutter/material.dart';

// --- In lib/features/posts/view/feed_screen.dart (Placeholder) ---
class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Feed')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.feed, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 20),
            Text(
              'Feed & Posts Feature',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const Text(
              '// TODO: Implement post feed UI here.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
