import 'package:flutter/material.dart';

class EventNearCard extends StatelessWidget {
  final String title;
  final String time;
  final String location;

  const EventNearCard({
    super.key,
    required this.title,
    required this.time,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.grey.shade300, blurRadius: 6, offset: const Offset(0, 3))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Events Near You 📍",
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.black,fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          Text("$time  •  $location", style: TextStyle(color: Colors.grey[700])),
        ],
      ),
    );
  }
}
