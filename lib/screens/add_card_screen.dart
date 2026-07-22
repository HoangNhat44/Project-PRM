import 'package:flutter/material.dart';
import 'package:project/models/credit_card.dart';
import 'package:project/services/firebase_service.dart';
import 'package:project/services/notification_service.dart';

class AddCardScreen extends StatefulWidget {
  final CreditCard? card; // Nếu có card thì là chế độ Sửa

  const AddCardScreen({super.key, this.card});

  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firebaseService = FirebaseService();
  
  late TextEditingController _bankNameController;
  late TextEditingController _lastFourController;
  late TextEditingController _gracePeriodController;
  late int _billingDay;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Khởi tạo controller với dữ liệu cũ nếu là chế độ Sửa
    _bankNameController = TextEditingController(text: widget.card?.bankName ?? '');
    _lastFourController = TextEditingController(text: widget.card?.lastFourDigits ?? '');
    _gracePeriodController = TextEditingController(text: widget.card?.gracePeriod.toString() ?? '15');
    _billingDay = widget.card?.billingDay ?? 20;
  }

  @override
  void dispose() {
    _bankNameController.dispose();
    _lastFourController.dispose();
    _gracePeriodController.dispose();
    super.dispose();
  }

  Future<void> _saveCard() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final cardData = CreditCard(
        id: widget.card?.id,
        userId: _firebaseService.currentUser!.uid,
        bankName: _bankNameController.text.trim(),
        lastFourDigits: _lastFourController.text.trim(),
        billingDay: _billingDay,
        gracePeriod: int.parse(_gracePeriodController.text),
      );

      if (widget.card == null) {
        // Thêm mới và lấy ID trả về
        final newId = await _firebaseService.addCreditCard(cardData).timeout(const Duration(seconds: 5));
        cardData.id = newId;
      } else {
        // Cập nhật
        await _firebaseService.updateCreditCard(cardData).timeout(const Duration(seconds: 5));
      }
      
      // Bây giờ cardData đã chắc chắn có ID, gọi thông báo sẽ không lỗi
      await NotificationService().scheduleCardReminders(cardData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.card == null ? 'Đã thêm thẻ thành công!' : 'Đã cập nhật thẻ!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        if (mounted) Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteCard() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc chắn muốn xóa thẻ này? Các gói đăng ký liên kết sẽ bị mất thông tin thẻ.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Xóa', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      await _firebaseService.deleteCreditCard(widget.card!.id!);
      await NotificationService().cancelCardReminders(widget.card!.id!);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa thẻ thành công')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.card != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Sửa Thẻ Tín Dụng' : 'Thêm Thẻ Tín Dụng'),
        actions: [
          if (isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: _deleteCard,
            )
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(child: Icon(Icons.credit_card, size: 80, color: Colors.grey)),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Thông tin thẻ'),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _bankNameController,
                    decoration: const InputDecoration(
                      labelText: 'Tên thẻ / Ngân hàng',
                      hintText: 'VD: Techcombank Visa',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v!.isEmpty ? 'Vui lòng nhập tên ngân hàng' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _lastFourController,
                    decoration: const InputDecoration(
                      labelText: '4 số cuối',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                  ),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Cấu hình chu kỳ sao kê'),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: _billingDay,
                    decoration: const InputDecoration(
                      labelText: 'Ngày chốt sao kê hàng tháng',
                      border: OutlineInputBorder(),
                    ),
                    items: List.generate(31, (index) => index + 1).map((int value) {
                      return DropdownMenuItem<int>(
                        value: value,
                        child: Text('Ngày $value'),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => _billingDay = value!),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _gracePeriodController,
                    decoration: const InputDecoration(
                      labelText: 'Số ngày gia hạn thanh toán',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _saveCard,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black87,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(isEdit ? 'CẬP NHẬT THẺ' : 'LƯU THÔNG TIN THẺ', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueGrey));
  }
}
