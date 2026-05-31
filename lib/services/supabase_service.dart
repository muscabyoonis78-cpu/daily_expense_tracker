import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/transaction_model.dart';
import '../models/budget_model.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // Auth
  Future<AuthResponse> signUp(
    String email,
    String password,
    String name,
  ) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': name},
    );

    return response;
  }

  Future<AuthResponse> signIn(String email, String password) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  User? get currentUser => _client.auth.currentUser;

  Future<Map<String, dynamic>?> getUserProfile() async {
    final user = currentUser;
    if (user == null) return null;
    return await _client.from('users').select().eq('id', user.id).maybeSingle();
  }

  // Transactions
  Future<List<TransactionModel>> getTransactions() async {
    final user = currentUser;
    if (user == null) return [];

    final response = await _client
        .from('transactions')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => TransactionModel.fromJson(json))
        .toList();
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    await _client.from('transactions').insert(transaction.toJson());
  }

  Future<void> deleteTransaction(String id) async {
    await _client.from('transactions').delete().eq('id', id);
  }

  // Budget
  Future<BudgetModel?> getBudget() async {
    final response = await _client.from('budgets').select().maybeSingle();

    if (response == null) return null;
    return BudgetModel.fromJson(response);
  }

  Future<void> updateBudget(BudgetModel budget) async {
    await _client.from('budgets').upsert(budget.toJson());
  }

  Future<void> resetData() async {
    final userId = currentUser?.id;
    if (userId != null) {
      await _client.from('transactions').delete().eq('user_id', userId);
      await _client.from('budgets').delete().eq('user_id', userId);
    }
  }
}
