import 'package:flutter/material.dart';

class WalletCard extends StatelessWidget {
  final String name;
  final String type;
  final String balance;

  const WalletCard({super.key, required this.name, required this.type, required this.balance});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(type, style: const TextStyle(color: Color(0xFF9E9E9E), fontSize: 12)),
            ],
          ),
          Text(balance, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
