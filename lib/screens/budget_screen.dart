import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../providers/finance_provider.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final _budgetController = TextEditingController();

  void _showUpdateDialog(double current) {
    _budgetController.text = current.toString();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Bedel Miisaaniyadda"),
        content: TextFormField(
          controller: _budgetController,
          decoration: const InputDecoration(labelText: "Lacagta Bisha", prefixText: "\$ "),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Jooji")),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(_budgetController.text);
              if (amount != null) {
                Provider.of<FinanceProvider>(context, listen: false).updateBudget(amount);
                Navigator.pop(context);
              }
            },
            child: const Text("Kaydi"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final finance = Provider.of<FinanceProvider>(context);
    final budgetAmount = finance.budget?.monthlyBudget ?? 0;
    final spent = finance.totalExpenses;
    final remaining = budgetAmount - spent;
    final percent = budgetAmount > 0 ? (spent / budgetAmount).clamp(0.0, 1.1) : 0.0;
    
    final isExceeded = spent > budgetAmount && budgetAmount > 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Miisaaniyadda")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            if (isExceeded)
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(color: Colors.red.shade100, borderRadius: BorderRadius.circular(12)),
                child: const Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: AppColors.expense),
                    SizedBox(width: 12),
                    Expanded(child: Text("Feejignaan! Waxaad dhaaftay miisaaniyaddaadii bishaan.", style: TextStyle(color: AppColors.expense, fontWeight: FontWeight.bold))),
                  ],
                ),
              ),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [BoxShadow(color: AppColors.cardShadow, blurRadius: 15, offset: Offset(0, 8))],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Miisaaniyadda Bisha", style: TextStyle(color: AppColors.textLight)),
                      IconButton(onPressed: () => _showUpdateDialog(budgetAmount), icon: const Icon(Icons.edit, size: 20)),
                    ],
                  ),
                  Text("\$${budgetAmount.toStringAsFixed(2)}", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 32),
                  LinearProgressIndicator(
                    value: percent,
                    minHeight: 12,
                    backgroundColor: Colors.grey.shade100,
                    valueColor: AlwaysStoppedAnimation<Color>(isExceeded ? AppColors.expense : AppColors.primary),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildMiniInfo("La kharash gareeyay", spent, AppColors.expense),
                      _buildMiniInfo("Haraaga", remaining, remaining < 0 ? AppColors.expense : AppColors.primary),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniInfo(String label, double amount, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
        Text("\$${amount.toStringAsFixed(2)}", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}
