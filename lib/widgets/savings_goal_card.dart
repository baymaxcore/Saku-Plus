import 'package:flutter/material.dart';

class SavingsGoalCard extends StatelessWidget {
  final String name;
  final String progressText;
  final double progress;

  const SavingsGoalCard({super.key, required this.name, required this.progressText, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: progress, color: const Color(0xFF4CAF50), backgroundColor: const Color(0xFFE8F5E9)),
          const SizedBox(height: 8),
          Text(progressText, style: const TextStyle(color: Color(0xFF9E9E9E))),
        ],
      ),
    );
  }
}
