import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/subscription.dart';
import '../models/credit_card.dart';
import 'package:flutter/foundation.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  Future<UserCredential?> signIn(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      debugPrint("Sign In Error: $e");
      rethrow;
    }
  }

  Future<UserCredential?> signUp(String email, String password) async {
    try {
      return await _auth.createUserWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      debugPrint("Sign Up Error: $e");
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // --- CREDIT CARDS ---
  Future<String> addCreditCard(CreditCard card) async {
    final docRef = await _db.collection('cards').add(card.toMap());
    debugPrint("Card Added to Firestore with ID: ${docRef.id}");
    return docRef.id;
  }

  Future<void> updateCreditCard(CreditCard card) {
    return _db.collection('cards').doc(card.id).update(card.toMap());
  }

  Future<void> deleteCreditCard(String id) {
    return _db.collection('cards').doc(id).delete();
  }

  Stream<List<CreditCard>> getCards() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);
    
    return _db
        .collection('cards')
        .where('userId', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) => CreditCard.fromFirestore(doc)).toList();
        });
  }

  // --- SUBSCRIPTIONS ---
  Future<String> addSubscription(Subscription sub) async {
    final docRef = await _db.collection('subscriptions').add(sub.toMap());
    debugPrint("Subscription Added to Firestore with ID: ${docRef.id}");
    return docRef.id;
  }

  Future<void> updateSubscription(Subscription sub) {
    return _db.collection('subscriptions').doc(sub.id).update(sub.toMap());
  }

  Future<void> deleteSubscription(String id) {
    return _db.collection('subscriptions').doc(id).delete();
  }

  Stream<List<Subscription>> getSubscriptions() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _db
        .collection('subscriptions')
        .where('userId', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) {
          var list = snapshot.docs.map((doc) => Subscription.fromFirestore(doc)).toList();
          list.sort((a, b) => a.nextBillingDate.compareTo(b.nextBillingDate));
          return list;
        });
  }

  Map<String, dynamic> calculateBillingInfo(Subscription sub, CreditCard card) {
    DateTime billingDate = sub.nextBillingDate;
    DateTime statementDate = DateTime(billingDate.year, billingDate.month, card.billingDay);
    if (billingDate.day > card.billingDay) {
      statementDate = DateTime(billingDate.year, billingDate.month + 1, card.billingDay);
    }
    DateTime dueDate = statementDate.add(Duration(days: card.gracePeriod));
    return {'statementDate': statementDate, 'dueDate': dueDate};
  }
}
