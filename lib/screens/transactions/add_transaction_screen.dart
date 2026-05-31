import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../providers/finance_provider.dart';
import '../../models/transaction_model.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _descController = TextEditingController();

  TransactionType _selectedType = TransactionType.expense;
  String _selectedCategory = "Cunto";
  bool _isSaving = false;

  final List<String> _categories = [
    "Cunto",
    "Gaadiid",
    "Kirada",
    "Internet",
    "Shopping",
    "Kale",
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final finance = Provider.of<FinanceProvider>(context, listen: false);
      final success = await finance.addTransaction(
        title: _titleController.text.trim(),
        amount: double.parse(_amountController.text.trim()),
        type: _selectedType,
        category: _selectedCategory,
        description: _descController.text.trim(),
      );

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ Transaction si guul leh ayaa loo keydiyay!"),
            backgroundColor: AppColors.income,
          ),
        );
        Navigator.pop(context);
      } else {
        final errorMsg =
            finance.error ??
            "Keydinta waxay ku guuldareysatay. Isku day mar kale.";
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ $errorMsg"),
            backgroundColor: AppColors.expense,
            duration: const Duration(seconds: 5),
          ),
        );
        finance.clearError();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ Khalad: ${e.toString()}"),
          backgroundColor: AppColors.expense,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(title: const Text("Ku dar Transaction")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text("Kharash")),
                      selected: _selectedType == TransactionType.expense,
                      onSelected: (val) => setState(
                        () => _selectedType = TransactionType.expense,
                      ),
                      selectedColor: AppColors.expense.withValues(alpha: 0.2),
                      labelStyle: TextStyle(
                        color: _selectedType == TransactionType.expense
                            ? AppColors.expense
                            : Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text("Dakhli")),
                      selected: _selectedType == TransactionType.income,
                      onSelected: (val) => setState(
                        () => _selectedType = TransactionType.income,
                      ),
                      selectedColor: AppColors.income.withValues(alpha: 0.2),
                      labelStyle: TextStyle(
                        color: _selectedType == TransactionType.income
                            ? AppColors.income
                            : Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: "Title",
                  border: OutlineInputBorder(),
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? "Fadlan geli Title-ka"
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: "Lacagta",
                  prefixText: "\$ ",
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return "Fadlan geli lacagta";
                  }
                  final parsed = double.tryParse(val.trim());
                  if (parsed == null || parsed <= 0) {
                    return "Fadlan geli lacag sax ah (tusaale: 100)";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: InputDecoration(
                  labelText: "Qaybta",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(
                    _selectedType == TransactionType.income
                        ? Icons.input
                        : Icons.outbox,
                    color: AppColors.primary,
                  ),
                ),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) => setState(() => _selectedCategory = val!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: "Faahfaahin dheeraad ah",
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Text("Kaydi"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
