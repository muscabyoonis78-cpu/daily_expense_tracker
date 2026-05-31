import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../models/budget_model.dart';
import '../services/supabase_service.dart';
import 'package:uuid/uuid.dart';

class FinanceProvider with ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();

  List<TransactionModel> _transactions = [];
  BudgetModel? _budget;
  bool _isLoading = false;
  String? _error;

  List<TransactionModel> get transactions => _transactions;
  BudgetModel? get budget => _budget;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void clearError() {
    _error = null;
    notifyListeners();
  }

  double get totalIncome => _transactions
      .where((t) => t.type == TransactionType.income)
      .fold(0, (sum, t) => sum + t.amount);

  double get totalExpenses => _transactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0, (sum, t) => sum + t.amount);

  double get balance => totalIncome - totalExpenses;

  Future<void> fetchTransactions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _transactions = await _supabaseService.getTransactions();
    } catch (e) {
      _error = "Waan ku xunnahay, xogta lama soo aqrin karo: ${e.toString()}";
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchBudget() async {
    try {
      _budget = await _supabaseService.getBudget();
      notifyListeners();
    } catch (e) {
      debugPrint("Error fetching budget: $e");
    }
  }

  Future<bool> addTransaction({
    required String title,
    required double amount,
    required TransactionType type,
    required String category,
    String description = '',
  }) async {
    final user = _supabaseService.currentUser;
    if (user == null) {
      _error = "Ma jirto user soo galay. Fadlan dib u gal.";
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final transaction = TransactionModel(
        id: const Uuid().v4(),
        userId: user.id,
        title: title,
        amount: amount,
        type: type,
        category: category,
        description: description,
        createdAt: DateTime.now(),
      );
      await _supabaseService.addTransaction(transaction);
      await fetchTransactions();
      return true;
    } catch (e) {
      _error = "Keydinta waxay ku guuldareysatay: ${e.toString()}";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> deleteTransaction(String id) async {
    await _supabaseService.deleteTransaction(id);
    await fetchTransactions();
  }

  Future<void> updateBudget(double amount) async {
    final user = _supabaseService.currentUser;
    if (user == null) return;

    final newBudget = BudgetModel(
      id: _budget?.id ?? const Uuid().v4(),
      userId: user.id,
      monthlyBudget: amount,
      createdAt: DateTime.now(),
    );

    await _supabaseService.updateBudget(newBudget);
    await fetchBudget();
  }

  Future<void> resetAllData() async {
    await _supabaseService.resetData();
    _transactions = [];
    _budget = null;
    notifyListeners();
  }
}
