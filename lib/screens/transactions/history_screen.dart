import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../providers/finance_provider.dart';
import '../../models/transaction_model.dart';
import 'package:intl/intl.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filter = "All";

  @override
  Widget build(BuildContext context) {
    final finance = Provider.of<FinanceProvider>(context);

    final filteredTransactions = finance.transactions.where((tx) {
      if (_filter == "Income") return tx.type == TransactionType.income;
      if (_filter == "Expense") return tx.type == TransactionType.expense;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text("History"),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                _buildFilterChip("All"),
                const SizedBox(width: 8),
                _buildFilterChip("Income"),
                const SizedBox(width: 8),
                _buildFilterChip("Expense"),
              ],
            ),
          ),
        ),
      ),
      body: finance.isLoading
          ? const Center(child: CircularProgressIndicator())
          : filteredTransactions.isEmpty
          ? const Center(child: Text("No transactions found."))
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: filteredTransactions.length,
              itemBuilder: (context, index) {
                final tx = filteredTransactions[index];
                return _buildTransactionCard(tx, finance);
              },
            ),
    );
  }

  Widget _buildFilterChip(String label) {
    bool isSelected = _filter == label;
    return GestureDetector(
      onTap: () => setState(() => _filter = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textBody,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionCard(TransactionModel tx, FinanceProvider finance) {
    final isIncome = tx.type == TransactionType.income;
    return Dismissible(
      key: Key(tx.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.expense,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (dir) => finance.deleteTransaction(tx.id),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey.shade100),
        ),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: (isIncome ? AppColors.income : AppColors.expense)
                .withValues(alpha: 0.1),
            child: Icon(
              isIncome ? Icons.add : Icons.remove,
              color: isIncome ? AppColors.income : AppColors.expense,
            ),
          ),
          title: Text(
            tx.title,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tx.category),
              Text(
                DateFormat('dd MMM, yyyy HH:mm').format(tx.createdAt),
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
          trailing: Text(
            "${isIncome ? '+' : '-'} \$${tx.amount.toStringAsFixed(2)}",
            style: TextStyle(
              color: isIncome ? AppColors.income : AppColors.expense,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          isThreeLine: true,
        ),
      ),
    );
  }
}
