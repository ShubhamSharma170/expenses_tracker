import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class BudgetService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _budgetDoc(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('settings')
        .doc('budget');
  }

  // Stream the user's monthly budget limit in real time
  Stream<double> getMonthlyBudgetStream(String uid) {
    return _budgetDoc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        return 0.0;
      }
      return (snapshot.data()!['monthlyLimit'] as num?)?.toDouble() ?? 0.0;
    });
  }

  // Save or update the user's monthly budget limit
  Future<bool> saveMonthlyBudget(String uid, double amount) async {
    try {
      await _budgetDoc(uid).set({
        'monthlyLimit': amount,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return true;
    } catch (e) {
      debugPrint('Error saving monthly budget: $e');
      return false;
    }
  }
}