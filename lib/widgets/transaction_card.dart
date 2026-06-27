import 'package:flutter/material.dart';

class TransactionCard extends StatelessWidget {
  final String category;
  final String walletName;
  final String date;
  final String amount;
  final bool isExpense;

  const TransactionCard({
    super.key,
    required this.category,
    required this.walletName,
    required this.date,
    required this.amount,
    required this.isExpense,
  });

  @override
  Widget build(BuildContext context) {
    final color = isExpense ? const Color(0xFFFF5252) : const Color(0xFF4CAF50);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: color.withOpacity(0.2), child: Icon(isExpense ? Icons.shopping_cart : Icons.attach_money, color: color)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(category, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(walletName, style: const TextStyle(color: Color(0xFF9E9E9E), fontSize: 12)),
                const SizedBox(height: 4),
                Text(date, style: const TextStyle(color: Color(0xFF9E9E9E), fontSize: 12)),
              ],
            ),
          ),
          Text(amount, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
