import 'package:flutter/material.dart';

// --- In lib/features/booking/view/booking_screen.dart (Placeholder) ---
class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 20),
            Text(
              'Bookings & Ratings Feature',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const Text(
              '// TODO: Implement booking list and rating system.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
