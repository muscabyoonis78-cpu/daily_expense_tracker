import 'package:flutter/material.dart';

enum TransactionType { income, expense }

class TransactionModel {
  final String id;
  final String userId;
  final String title;
  final double amount;
  final TransactionType type;
  final String category;
  final String description;
  final DateTime createdAt;

  TransactionModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    this.description = '',
    required this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      userId: json['user_id'],
      title: json['title'],
      amount: (json['amount'] as num).toDouble(),
      type: json['type'] == 'income'
          ? TransactionType.income
          : TransactionType.expense,
      category: json['category'],
      description: json['description'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'amount': amount,
      'type': type == TransactionType.income ? 'income' : 'expense',
      'category': category,
      'description': description,
      'created_at': createdAt.toIso8601String(),
    };
  }

  IconData get categoryIcon {
    switch (category) {
      case 'Cunto':
        return Icons.restaurant_rounded;
      case 'Gaadiid':
        return Icons.directions_car_rounded;
      case 'Kirada':
        return Icons.home_rounded;
      case 'Internet':
        return Icons.wifi_rounded;
      case 'Shopping':
        return Icons.shopping_bag_rounded;
      case 'Dakhli':
        return Icons.payments_rounded;
      case 'Mushaar':
        return Icons.work_rounded;
      case 'Hadiyad':
        return Icons.card_giftcard_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  Color get categoryColor {
    switch (category) {
      case 'Cunto':
        return Colors.orange;
      case 'Gaadiid':
        return Colors.blue;
      case 'Kirada':
        return Colors.purple;
      case 'Internet':
        return Colors.cyan;
      case 'Shopping':
        return Colors.pink;
      case 'Dakhli':
        return Colors.green;
      case 'Mushaar':
        return Colors.teal;
      case 'Hadiyad':
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }
}
