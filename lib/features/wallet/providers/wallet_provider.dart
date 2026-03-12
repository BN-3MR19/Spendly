import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/budget_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider for monthly income
final monthlyIncomeProvider = StateProvider<double>((ref) => 15000.0);

/// Provider for wallet budgets
final walletProvider = StateNotifierProvider<WalletNotifier, List<BudgetModel>>((ref) {
  return WalletNotifier();
});

class WalletNotifier extends StateNotifier<List<BudgetModel>> {
  WalletNotifier()
    : super([
        BudgetModel(
          id: '1',
          title: 'Food',
          spentAmount: 1350.0,
          limitAmount: 2000.0,
          icon: Icons.restaurant,
        ),
        BudgetModel(
          id: '2',
          title: 'Transportation',
          spentAmount: 450.0,
          limitAmount: 800.0,
          icon: Icons.directions_car,
        ),
        BudgetModel(
          id: '3',
          title: 'Gym',
          spentAmount: 500.0,
          limitAmount: 500.0,
          icon: Icons.fitness_center,
        ),
        BudgetModel(
          id: '4',
          title: 'Entertainment',
          spentAmount: 300.0,
          limitAmount: 600.0,
          icon: Icons.movie,
        ),
        BudgetModel(
          id: '5',
          title: 'Shopping',
          spentAmount: 800.0,
          limitAmount: 1500.0,
          icon: Icons.shopping_bag,
        ),
        BudgetModel(
          id: '6',
          title: 'Utilities',
          spentAmount: 650.0,
          limitAmount: 1000.0,
          icon: Icons.receipt_long,
        ),
      ]);

  void addBudget(BudgetModel budget) {
    state = [...state, budget];
  }

  void updateBudget(BudgetModel updatedBudget) {
    state = [
      for (final budget in state)
        if (budget.id == updatedBudget.id) updatedBudget else budget,
    ];
  }

  double calculateProgress(BudgetModel budget) {
    if (budget.limitAmount == 0) return 0.0;
    return (budget.spentAmount / budget.limitAmount).clamp(0.0, 1.0);
  }
}
