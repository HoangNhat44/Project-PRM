import 'package:flutter/material.dart';
import 'package:project/models/subscription.dart';
import 'package:project/models/credit_card.dart';
import 'package:project/services/firebase_service.dart';
import 'package:project/services/notification_service.dart';

class AddSubscriptionScreen extends StatefulWidget {
  const AddSubscriptionScreen({super.key});

  @override
  State<AddSubscriptionScreen> createState() => _AddSubscriptionScreenState();
}

class _AddSubscriptionScreenState extends State<AddSubscriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firebaseService = FirebaseService();
  
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  String _cycle = 'Monthly';
  DateTime _selectedDate = DateTime.now();
  String? _selectedCardId;
  bool _isLoading = false;

  Future<void> _saveSubscription() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final newSub = Subscription(
        userId: _firebaseService.currentUser!.uid,
        name: _nameController.text.trim(),
        amount: double.parse(_amountController.text),
        cycle: _cycle,
        nextBillingDate: _selectedDate,
        cardId: _selectedCardId,
      );

      final newId = await _firebaseService.addSubscription(newSub).timeout(const Duration(seconds: 5));
      newSub.id = newId;
      
      // Đặt lịch thông báo nhắc sau 10 giây (DÀNH CHO TEST)
      await NotificationService().scheduleSubscriptionReminder(newSub, 1);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã thêm subscription thành công!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        if (mounted) {
          Navigator.pop(context);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thêm Subscription')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Thông tin dịch vụ'),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Tên dịch vụ (Netflix, Spotify...)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.apps),
                      ),
                      validator: (v) => v!.isEmpty ? 'Vui lòng nhập tên dịch vụ' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _amountController,
                      decoration: const InputDecoration(
                        labelText: 'Số tiền thanh toán',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.attach_money),
                        suffixText: 'VNĐ',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? 'Vui lòng nhập số tiền' : null,
                    ),
                    const SizedBox(height: 24),
                    _buildSectionTitle('Chu kỳ & Thời gian'),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _cycle,
                      decoration: const InputDecoration(
                        labelText: 'Chu kỳ thanh toán',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Monthly', child: Text('Hàng tháng')),
                        DropdownMenuItem(value: 'Yearly', child: Text('Hàng năm')),
                      ],
                      onChanged: (value) => setState(() => _cycle = value!),
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2101),
                        );
                        if (picked != null) setState(() => _selectedDate = picked);
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Ngày gia hạn tiếp theo',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text('${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}'),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildSectionTitle('Liên kết thanh toán'),
                    const SizedBox(height: 12),
                    StreamBuilder<List<CreditCard>>(
                      stream: _firebaseService.getCards(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const LinearProgressIndicator();
                        final cards = snapshot.data!;
                        return DropdownButtonFormField<String>(
                          value: _selectedCardId,
                          hint: const Text('Chọn thẻ thanh toán'),
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.credit_card),
                          ),
                          items: cards.map((card) {
                            return DropdownMenuItem(
                              value: card.id,
                              child: Text('${card.bankName} (**** ${card.lastFourDigits})'),
                            );
                          }).toList(),
                          onChanged: (value) => setState(() => _selectedCardId = value),
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _saveSubscription,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('LƯU SUBSCRIPTION', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepPurple));
  }
}
