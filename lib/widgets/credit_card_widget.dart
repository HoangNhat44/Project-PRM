import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/credit_card.dart';

class CreditCardWidget extends StatelessWidget {
  final CreditCard card;
  final int index;
  final double estimatedAmount;
  final VoidCallback? onTap;

  const CreditCardWidget({
    super.key,
    required this.card,
    required this.index,
    required this.estimatedAmount,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final daysLeft = card.daysUntilBilling;
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 280,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: index % 2 == 0 ? Colors.black87 : Colors.blueGrey[800],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(card.bankName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                const Icon(Icons.edit, color: Colors.white54, size: 18),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Sao kê dự kiến', style: TextStyle(color: Colors.white70, fontSize: 12)),
                Text(
                  formatter.format(estimatedAmount),
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('**** ${card.lastFourDigits}', style: const TextStyle(color: Colors.white54)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: daysLeft <= 5 ? Colors.redAccent : Colors.orangeAccent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('Chốt sau $daysLeft ngày', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
