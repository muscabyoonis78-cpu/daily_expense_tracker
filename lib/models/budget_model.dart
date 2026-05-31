class BudgetModel {
  final String id;
  final String userId;
  final double monthlyBudget;
  final DateTime createdAt;

  BudgetModel({
    required this.id,
    required this.userId,
    required this.monthlyBudget,
    required this.createdAt,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      id: json['id'],
      userId: json['user_id'],
      monthlyBudget: (json['monthly_budget'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'monthly_budget': monthlyBudget,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
