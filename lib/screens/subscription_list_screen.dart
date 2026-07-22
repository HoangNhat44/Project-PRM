import 'package:flutter/material.dart';
import '../models/subscription.dart';
import '../services/firebase_service.dart';
import '../widgets/subscription_tile.dart';
import 'subscription_detail_screen.dart';

class SubscriptionListScreen extends StatefulWidget {
  const SubscriptionListScreen({super.key});

  @override
  State<SubscriptionListScreen> createState() => _SubscriptionListScreenState();
}

class _SubscriptionListScreenState extends State<SubscriptionListScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  String _searchQuery = '';
  String _filter = 'Tất cả';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách Subscription'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Tìm kiếm dịch vụ...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey[200],
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildFilterChip('Tất cả'),
                _buildFilterChip('Đang bật'),
                _buildFilterChip('Đã hủy'),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Subscription>>(
              stream: _firebaseService.getSubscriptions(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Chưa có gói đăng ký nào.'));
                }

                var subs = snapshot.data!.where((sub) {
                  final matchesSearch = sub.name.toLowerCase().contains(_searchQuery);
                  final matchesFilter = _filter == 'Tất cả' || 
                                      (_filter == 'Đang bật' && sub.isActive) || 
                                      (_filter == 'Đã hủy' && !sub.isActive);
                  return matchesSearch && matchesFilter;
                }).toList();

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: subs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final sub = subs[index];
                    return SubscriptionTile(
                      sub: sub,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => SubscriptionDetailScreen(subscription: sub)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _filter == label;
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (val) => setState(() => _filter = label),
        selectedColor: Colors.deepPurple[100],
        checkmarkColor: Colors.deepPurple,
      ),
    );
  }
}
