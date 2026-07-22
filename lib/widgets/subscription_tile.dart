import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/subscription.dart';

class SubscriptionTile extends StatelessWidget {
  final Subscription sub;
  final VoidCallback? onTap;

  const SubscriptionTile({super.key, required this.sub, this.onTap});

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');
    final daysLeft = sub.daysLeft;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            const CircleAvatar(backgroundColor: Colors.deepPurple, child: Icon(Icons.apps, color: Colors.white)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(sub.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('Còn $daysLeft ngày', style: TextStyle(color: daysLeft <= 3 ? Colors.red : Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            Text(formatter.format(sub.amount), style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
