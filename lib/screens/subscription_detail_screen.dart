import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/subscription.dart';
import '../models/credit_card.dart';
import '../services/firebase_service.dart';
import '../services/notification_service.dart';

class SubscriptionDetailScreen extends StatefulWidget {
  final Subscription subscription;
  const SubscriptionDetailScreen({super.key, required this.subscription});

  @override
  State<SubscriptionDetailScreen> createState() => _SubscriptionDetailScreenState();
}

class _SubscriptionDetailScreenState extends State<SubscriptionDetailScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');

  Future<void> _deleteSubscription() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc chắn muốn xóa vĩnh viễn Subscription này?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _firebaseService.deleteSubscription(widget.subscription.id!);
      await NotificationService().cancelReminder(widget.subscription.id!);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã xóa subscription thành công')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết Subscription'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: _deleteSubscription,
          ),
        ],
      ),
      body: StreamBuilder<List<CreditCard>>(
        stream: _firebaseService.getCards(),
        builder: (context, snapshot) {
          CreditCard? linkedCard;
          if (snapshot.hasData && widget.subscription.cardId != null) {
            linkedCard = snapshot.data!.firstWhere(
              (c) => c.id == widget.subscription.cardId,
              orElse: () => CreditCard(userId: '', bankName: 'N/A', lastFourDigits: '', billingDay: 0, gracePeriod: 0),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildServiceHeader(),
                const SizedBox(height: 24),
                if (linkedCard != null && linkedCard.bankName != 'N/A')
                  _buildLogicSection(linkedCard)
                else
                  const Text('Không có thẻ liên kết', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 24),
                _buildStatusSection(),
                const SizedBox(height: 32),
                _buildActionButtons(context),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildServiceHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.deepPurple[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.apps, color: Colors.deepPurple, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.subscription.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(
                  widget.subscription.cycle == 'Monthly' ? 'Gia hạn hàng tháng' : 'Gia hạn hàng năm',
                  style: const TextStyle(color: Colors.grey),
                ),
                Text(
                  formatter.format(widget.subscription.amount),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogicSection(CreditCard card) {
    // Sử dụng logic đã viết trong FirebaseService
    final billingInfo = _firebaseService.calculateBillingInfo(widget.subscription, card);
    final DateFormat df = DateFormat('dd/MM/yyyy');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('LOGIC THANH TOÁN THẺ', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blueGrey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blueGrey[100]!),
          ),
          child: Column(
            children: [
              _buildLogicRow(Icons.credit_card, 'Thẻ liên kết', '${card.bankName} (**** ${card.lastFourDigits})'),
              const Divider(),
              _buildLogicRow(Icons.receipt_long, 'Kỳ sao kê', 'Tháng ${billingInfo['statementDate'].month} (Chốt ${card.billingDay})'),
              const Divider(),
              _buildLogicRow(Icons.event_available, 'Hạn trả ngân hàng', df.format(billingInfo['dueDate']), isHighlight: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLogicRow(IconData icon, String label, String value, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.blueGrey),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(color: Colors.blueGrey)),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isHighlight ? Colors.redAccent : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('TRẠNG THÁI GIAO DỊCH', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildStatusTag('Dự kiến', Colors.blue, widget.subscription.isActive),
            const SizedBox(width: 8),
            _buildStatusTag('Đã hủy', Colors.grey, !widget.subscription.isActive),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusTag(String label, Color color, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? color : Colors.transparent,
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: isActive ? Colors.white : color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.help_outline),
            label: const Text('HƯỚNG DẪN HỦY DỊCH VỤ'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              side: const BorderSide(color: Colors.deepPurple),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (widget.subscription.isActive)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                setState(() => widget.subscription.isActive = false);
                await _firebaseService.updateSubscription(widget.subscription);
                await NotificationService().cancelReminder(widget.subscription.id!);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã đánh dấu hủy gói đăng ký')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[50],
                foregroundColor: Colors.red,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('ĐÃ HỦY GÓI NÀY', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
      ],
    );
  }
}
