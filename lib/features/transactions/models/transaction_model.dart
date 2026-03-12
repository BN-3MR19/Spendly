import 'package:flutter/material.dart';

/// Transaction model for tracking expenses and income
class Transaction {
  final String id;
  final String title;
  final String description;
  final double amount; // Positive for income, negative for expense
  final DateTime date;
  final String category; // Links to budget category
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final TransactionType type;

  Transaction({
    required this.id,
    required this.title,
    required this.description,
    required this.amount,
    required this.date,
    required this.category,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.type,
  });

  bool get isIncome => type == TransactionType.income;
  bool get isExpense => type == TransactionType.expense;

  Transaction copyWith({
    String? id,
    String? title,
    String? description,
    double? amount,
    DateTime? date,
    String? category,
    IconData? icon,
    Color? iconColor,
    Color? iconBgColor,
    TransactionType? type,
  }) {
    return Transaction(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      category: category ?? this.category,
      icon: icon ?? this.icon,
      iconColor: iconColor ?? this.iconColor,
      iconBgColor: iconBgColor ?? this.iconBgColor,
      type: type ?? this.type,
    );
  }
}

enum TransactionType {
  income,
  expense,
}
