import 'dart:async';
import 'package:exppence_tracker/services/budget_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class BudgetProvider with ChangeNotifier {
  final BudgetService _budgetService = BudgetService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  double _monthlyBudget = 0.0;
  bool _isLoading = false;

  StreamSubscription<double>? _budgetSubscription;
  StreamSubscription<User?>? _authSubscription;

  double get monthlyBudget => _monthlyBudget;
  bool get isLoading => _isLoading;
  bool get hasBudget => _monthlyBudget > 0;

  BudgetProvider() {
    _authSubscription = _auth.authStateChanges().listen((User? user) {
      if (user != null) {
        _listenToBudget(user.uid);
      } else {
        _budgetSubscription?.cancel();
        _monthlyBudget = 0.0;
        notifyListeners();
      }
    });
  }

  void _listenToBudget(String uid) {
    _budgetSubscription?.cancel();
    _budgetSubscription = _budgetService.getMonthlyBudgetStream(uid).listen((
      limit,
    ) {
      _monthlyBudget = limit;
      notifyListeners();
    });
  }

  Future<bool> updateMonthlyBudget(double amount) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || amount < 0) return false;

    _isLoading = true;
    notifyListeners();

    final success = await _budgetService.saveMonthlyBudget(uid, amount);

    _isLoading = false;
    notifyListeners();
    return success;
  }

  @override
  void dispose() {
    _budgetSubscription?.cancel();
    _authSubscription?.cancel();
    super.dispose();
  }
}