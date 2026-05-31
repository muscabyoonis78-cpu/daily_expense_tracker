import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants.dart';
import '../providers/finance_provider.dart';
import '../models/transaction_model.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final finance = Provider.of<FinanceProvider>(context);
    final expenses = finance.transactions
        .where((t) => t.type == TransactionType.expense)
        .toList();

    // Group expenses by category
    Map<String, double> categoryData = {};
    for (var t in expenses) {
      categoryData[t.category] = (categoryData[t.category] ?? 0) + t.amount;
    }

    final totalExp = finance.totalExpenses;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Analytics"), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Category Spending",
              style: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "See where your money goes.",
              style: TextStyle(color: AppColors.textLight),
            ),
            const SizedBox(height: 40),
            if (expenses.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 60),
                  child: Column(
                    children: [
                      Icon(
                        Icons.analytics_outlined,
                        size: 80,
                        color: Colors.grey.shade200,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "No data yet.",
                        style: TextStyle(color: AppColors.textLight),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              SizedBox(
                height: 220,
                child: Stack(
                  children: [
                    PieChart(
                      PieChartData(
                        sectionsSpace: 6,
                        centerSpaceRadius: 65,
                        startDegreeOffset: -90,
                        sections: _buildSections(categoryData, finance),
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Total",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: AppColors.textLight,
                            ),
                          ),
                          Text(
                            "\$${totalExp.toStringAsFixed(0)}",
                            style: GoogleFonts.outfit(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textBody,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              _buildCategoryList(categoryData, totalExp),
            ],
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _buildSections(
    Map<String, double> data,
    FinanceProvider finance,
  ) {
    return data.entries.map((e) {
      // Find a transaction of this category to get the color
      final sample = finance.transactions.firstWhere(
        (t) => t.category == e.key,
      );
      return PieChartSectionData(
        color: sample.categoryColor,
        value: e.value,
        title: "",
        radius: 25,
        badgeWidget: null,
      );
    }).toList();
  }

  Widget _buildCategoryList(Map<String, double> data, double total) {
    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: data.entries.map((e) {
        final percentage = (e.value / total) * 100;
        // Mocking icon and color logic since it's in TransactionModel
        // For a real app, I'd have a category helper.
        // But since I'm in ReportsScreen, I'll just use dummy for a moment or better:
        // iterate and find an actual tx to get visuals.
        // Actually, let's just use generic logic for the UI beauty.

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.category_outlined,
                  size: 20,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.key,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${percentage.toStringAsFixed(1)}% of total",
                      style: const TextStyle(
                        color: AppColors.textLight,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                "\$${e.value.toStringAsFixed(2)}",
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
