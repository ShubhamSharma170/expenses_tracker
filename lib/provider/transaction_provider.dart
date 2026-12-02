import 'dart:async';
import 'package:exppence_tracker/models/transaction_model.dart';
import 'package:exppence_tracker/services/firebase_services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

enum TransactionFilter { all, income, expense }

class TransactionProvider with ChangeNotifier {
  final FirestoreServices _firestoreServices = FirestoreServices();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<TransactionModel> _transactions = [];
  TransactionFilter _selectedFilter = TransactionFilter.all;
  StreamSubscription<List<TransactionModel>>? _transactionSubscription;
  StreamSubscription<User?>? _authSubscription;

  // Automatically react to user login and logout events
  TransactionProvider() {
    _authSubscription = _auth.authStateChanges().listen((User? user) {
      if (user != null) {
        listenToTransactions(user.uid);
      } else {
        // Clear previous user's data and stop listening on logout
        _transactionSubscription?.cancel();
        _transactions = [];
        _selectedFilter = TransactionFilter.all;
        notifyListeners();
      }
    });
  }

  // Return an unmodifiable list of all transactions
  List<TransactionModel> get transactions => List.unmodifiable(_transactions);

  TransactionFilter get selectedFilter => _selectedFilter;

  // Return transactions filtered by the active filter option
  List<TransactionModel> get filteredTransactions {
    switch (_selectedFilter) {
      case TransactionFilter.income:
        return List.unmodifiable(
          _transactions.where((item) => item.type == TransactionType.income),
        );
      case TransactionFilter.expense:
        return List.unmodifiable(
          _transactions.where((item) => item.type == TransactionType.expense),
        );
      case TransactionFilter.all:
        return List.unmodifiable(_transactions);
    }
  }

  // Update the active transaction filter and rebuild listeners
  void setFilter(TransactionFilter filter) {
    if (_selectedFilter != filter) {
      _selectedFilter = filter;
      notifyListeners();
    }
  }

  // Calculate total income from the current user's transactions
  double get totalIncome {
    return transactions
        .where((item) => item.type == TransactionType.income)
        .fold(0.0, (previousValue, item) => previousValue + item.amount);
  }

  // Calculate total expenses from the current user's transactions
  double get totalExpenses {
    return transactions
        .where((item) => item.type == TransactionType.expense)
        .fold(0.0, (previousValue, item) => previousValue + item.amount);
  }

  // Calculate net balance by subtracting total expenses from total income
  double get totalBalance {
    return totalIncome - totalExpenses;
  }

  // Filter transactions belonging only to the current month and year
  List<TransactionModel> get currentMonthTransactions {
    final now = DateTime.now();
    return _transactions.where((tx) {
      return tx.date.year == now.year && tx.date.month == now.month;
    }).toList();
  }

  // Total expenses for the current month
  double get currentMonthExpenses {
    return currentMonthTransactions
        .where((tx) => tx.type == TransactionType.expense)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  // Total income for the current month
  double get currentMonthIncome {
    return currentMonthTransactions
        .where((tx) => tx.type == TransactionType.income)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  // Category-wise expense breakdown for the current month (sorted highest first)
  Map<String, double> get currentMonthExpenseCategories {
    final Map<String, double> totals = {};

    for (final tx in currentMonthTransactions) {
      if (tx.type == TransactionType.expense) {
        final categoryName = tx.category.trim().isEmpty
            ? 'Other'
            : tx.category.trim();
        totals[categoryName] = (totals[categoryName] ?? 0.0) + tx.amount;
      }
    }

    final sortedEntries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Map.fromEntries(sortedEntries);
  }

  // Group and sort category totals in descending order for the given transaction type
  Map<String, double> getCategoryBreakdown(TransactionType type) {
    final Map<String, double> totals = {};

    for (final tx in _transactions) {
      if (tx.type == type) {
        final categoryName = tx.category.trim().isEmpty
            ? 'Other'
            : tx.category.trim();
        totals[categoryName] = (totals[categoryName] ?? 0.0) + tx.amount;
      }
    }

    // Sort entries from highest amount to lowest amount
    final sortedEntries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Map.fromEntries(sortedEntries);
  }

  // Save a new transaction under the currently signed-in user's UID
  Future<void> addTransactionToFirebase(TransactionModel transaction) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw Exception('No authenticated user found.');
    }
    await _firestoreServices.addTransaction(uid, transaction);
  }

  // Remove a transaction locally for instant feedback and delete from Firestore
  Future<void> deleteTransaction(int index) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final removedTx = filteredTransactions[index]; // [UPDATED]
    _transactions.removeWhere((tx) => tx.id == removedTx.id); // [UPDATED]
    notifyListeners();

    if (removedTx.id.isNotEmpty) {
      try {
        await _firestoreServices.deleteTransaction(uid, removedTx.id);
      } catch (e) {
        // Restore the item locally if Firestore deletion fails
        _transactions.insert(index, removedTx);
        notifyListeners();
      }
    }
  }

  // Subscribe to real-time transaction updates for the given user UID
  void listenToTransactions(String uid) {
    _transactionSubscription?.cancel();
    _transactionSubscription = _firestoreServices.getTransactions(uid).listen((
      updatedList,
    ) {
      _transactions = updatedList;
      notifyListeners();
    });
  }

  // Cancel all active stream subscriptions when the provider is disposed
  @override
  void dispose() {
    _transactionSubscription?.cancel();
    _authSubscription?.cancel();
    super.dispose();
  }
}
