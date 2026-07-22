import 'package:cloud_firestore/cloud_firestore.dart';

class Subscription {
  String? id;
  String userId;
  String name;
  double amount;
  String cycle; 
  DateTime nextBillingDate;
  String? cardId;
  bool isActive;

  Subscription({
    this.id,
    required this.userId,
    required this.name,
    required this.amount,
    required this.cycle,
    required this.nextBillingDate,
    this.cardId,
    this.isActive = true,
  });

  // LOGIC: Quy đổi giá trị về hàng tháng
  double get monthlyAmount {
    if (cycle == 'Monthly') return amount;
    if (cycle == 'Yearly') return amount / 12;
    return amount;
  }

  // LOGIC: Tính số ngày còn lại
  int get daysLeft {
    return nextBillingDate.difference(DateTime.now()).inDays;
  }

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'name': name,
    'amount': amount,
    'cycle': cycle,
    'nextBillingDate': Timestamp.fromDate(nextBillingDate),
    'cardId': cardId,
    'isActive': isActive,
  };

  factory Subscription.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return Subscription(
      id: doc.id,
      userId: data['userId'] ?? '',
      name: data['name'] ?? '',
      amount: (data['amount'] ?? 0).toDouble(),
      cycle: data['cycle'] ?? 'Monthly',
      nextBillingDate: (data['nextBillingDate'] as Timestamp).toDate(),
      cardId: data['cardId'],
      isActive: data['isActive'] ?? true,
    );
  }
}
