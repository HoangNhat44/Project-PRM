import 'package:cloud_firestore/cloud_firestore.dart';

class CreditCard {
  String? id;
  String userId;
  String bankName;
  String lastFourDigits;
  int billingDay;
  int gracePeriod;

  CreditCard({
    this.id,
    required this.userId,
    required this.bankName,
    required this.lastFourDigits,
    required this.billingDay,
    required this.gracePeriod,
  });

  // LOGIC: Tính số ngày còn lại đến ngày chốt sao kê
  int get daysUntilBilling {
    final now = DateTime.now();
    DateTime billingDate = DateTime(now.year, now.month, billingDay);
    if (now.day > billingDay) {
      billingDate = DateTime(now.year, now.month + 1, billingDay);
    }
    return billingDate.difference(now).inDays;
  }

  // LOGIC: Tính ngày đến hạn thanh toán của kỳ hiện tại
  DateTime get dueDate {
    final now = DateTime.now();
    DateTime statementDate = DateTime(now.year, now.month, billingDay);
    if (now.day > billingDay) {
      statementDate = DateTime(now.year, now.month + 1, billingDay);
    }
    return statementDate.add(Duration(days: gracePeriod));
  }

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'bankName': bankName,
    'lastFourDigits': lastFourDigits,
    'billingDay': billingDay,
    'gracePeriod': gracePeriod,
  };

  factory CreditCard.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return CreditCard(
      id: doc.id,
      userId: data['userId'] ?? '',
      bankName: data['bankName'] ?? '',
      lastFourDigits: data['lastFourDigits'] ?? '',
      billingDay: data['billingDay'] ?? 20,
      gracePeriod: data['gracePeriod'] ?? 15,
    );
  }
}
