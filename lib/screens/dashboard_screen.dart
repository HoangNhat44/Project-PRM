import 'package:flutter/material.dart';
import '../models/credit_card.dart';
import '../models/subscription.dart';
import '../services/firebase_service.dart';
import '../widgets/total_expense_card.dart';
import '../widgets/credit_card_widget.dart';
import '../widgets/subscription_tile.dart';
import 'add_subscription_screen.dart';
import 'add_card_screen.dart';
import 'subscription_list_screen.dart';
import 'settings_screen.dart';
import 'subscription_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firebaseService = FirebaseService();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Subscription Trimmer', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen())),
          ),
        ],
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: StreamBuilder<List<Subscription>>(
        stream: firebaseService.getSubscriptions(),
        builder: (context, subSnapshot) {
          final subscriptions = subSnapshot.data ?? [];

          return StreamBuilder<List<CreditCard>>(
            stream: firebaseService.getCards(),
            builder: (context, cardSnapshot) {
              final cards = cardSnapshot.data ?? [];

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Tổng chi phí
                    TotalExpenseCard(
                      total: subscriptions.fold(0, (sum, item) => sum + item.monthlyAmount),
                    ),
                    const SizedBox(height: 24),
                    
                    _buildSectionHeader('Thẻ tín dụng của tôi'),
                    const SizedBox(height: 12),
                    // 2. Danh sách thẻ
                    if (cards.isEmpty)
                      const Text('Chưa có thẻ nào.')
                    else
                      SizedBox(
                        height: 180,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: cards.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final card = cards[index];
                            // Tính sao kê dự kiến cho thẻ này
                            final estimated = subscriptions
                                .where((s) => s.cardId == card.id && s.isActive)
                                .fold(0.0, (sum, item) => sum + item.amount);
                            
                            return CreditCardWidget(
                              card: card,
                              index: index,
                              estimatedAmount: estimated,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AddCardScreen(card: card),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    
                    const SizedBox(height: 24),
                    _buildSectionHeader(
                      'Sắp đến hạn thanh toán',
                      onSeeAll: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SubscriptionListScreen()),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // 3. Danh sách Subscription sắp tới (Chỉ hiện các gói đang hoạt động và đã được sort từ Service)
                    Builder(
                      builder: (context) {
                        final activeSubs = subscriptions.where((s) => s.isActive).toList();
                        if (activeSubs.isEmpty) return const Text('Trống.');
                        
                        return ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: activeSubs.take(5).length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final sub = activeSubs[index];
                            return SubscriptionTile(
                              sub: sub,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => SubscriptionDetailScreen(subscription: sub)),
                              ),
                            );
                          },
                        );
                      }
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddOptions(context),
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showAddOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const CircleAvatar(backgroundColor: Colors.deepPurple, child: Icon(Icons.apps, color: Colors.white)),
              title: const Text('Thêm Subscription'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const AddSubscriptionScreen()));
              },
            ),
            const Divider(),
            ListTile(
              leading: const CircleAvatar(backgroundColor: Colors.black87, child: Icon(Icons.credit_card, color: Colors.white)),
              title: const Text('Thêm Thẻ Tín Dụng'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const AddCardScreen()));
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onSeeAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        if (onSeeAll != null) TextButton(onPressed: onSeeAll, child: const Text('Xem tất cả')),
      ],
    );
  }
}
