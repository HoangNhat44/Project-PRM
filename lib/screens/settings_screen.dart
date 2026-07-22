import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _subReminder = true;
  int _subDays = 3;
  bool _cardBillingReminder = true;
  bool _cardDueReminder = true;
  String _notifTime = '09:00';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cấu hình thông báo'),
      ),
      body: ListView(
        children: [
          _buildHeader('Gói Subscription'),
          SwitchListTile(
            title: const Text('Nhắc nhở gia hạn'),
            subtitle: const Text('Gửi thông báo trước khi dịch vụ trừ tiền'),
            value: _subReminder,
            onChanged: (val) => setState(() => _subReminder = val),
          ),
          if (_subReminder)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Text('Nhắc trước: '),
                  SizedBox(
                    width: 60,
                    child: TextFormField(
                      initialValue: _subDays.toString(),
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(isDense: true),
                      onChanged: (val) => _subDays = int.tryParse(val) ?? 3,
                    ),
                  ),
                  const Text(' ngày'),
                ],
              ),
            ),
          const Divider(),
          _buildHeader('Thẻ tín dụng'),
          SwitchListTile(
            title: const Text('Ngày chốt sao kê'),
            subtitle: const Text('Nhắc để đối soát hóa đơn ngân hàng'),
            value: _cardBillingReminder,
            onChanged: (val) => setState(() => _cardBillingReminder = val),
          ),
          SwitchListTile(
            title: const Text('Ngày đến hạn thanh toán'),
            subtitle: const Text('Tránh bị phạt lãi ngân hàng'),
            value: _cardDueReminder,
            onChanged: (val) => setState(() => _cardDueReminder = val),
          ),
          const Divider(),
          _buildHeader('Thời gian & Hệ thống'),
          ListTile(
            title: const Text('Khung giờ nhận thông báo'),
            trailing: DropdownButton<String>(
              value: _notifTime,
              items: ['08:00', '09:00', '10:00', '20:00'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (val) => setState(() => _notifTime = val!),
            ),
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
              child: const Text('LƯU CẤU HÌNH'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
      ),
    );
  }
}
