import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../../wallet/providers/wallet_provider.dart';

/// Transaction provider that manages all transactions and links them to budgets
class TransactionNotifier extends StateNotifier<List<Transaction>> {
  TransactionNotifier(this.ref) : super(_initialTransactions);
  final Ref ref;

  /// Add a new transaction and update corresponding budget
  void addTransaction(Transaction transaction) {
    state = [...state, transaction];
    
    // If it's an expense, update the budget
    if (transaction.isExpense) {
      _updateBudgetSpending(transaction.category, transaction.amount.abs());
    }
  }

  /// Remove a transaction and update budget
  void removeTransaction(String id) {
    final transaction = state.firstWhere((t) => t.id == id);
    
    // If it's an expense, reduce budget spending
    if (transaction.isExpense) {
      _updateBudgetSpending(transaction.category, -transaction.amount.abs());
    }
    
    state = state.where((t) => t.id != id).toList();
  }

  /// Update a transaction
  void updateTransaction(Transaction updatedTransaction) {
    final oldTransaction = state.firstWhere((t) => t.id == updatedTransaction.id);
    
    // Revert old amount
    if (oldTransaction.isExpense) {
      _updateBudgetSpending(oldTransaction.category, -oldTransaction.amount.abs());
    }
    
    // Apply new amount
    if (updatedTransaction.isExpense) {
      _updateBudgetSpending(updatedTransaction.category, updatedTransaction.amount.abs());
    }
    
    state = [
      for (final t in state)
        if (t.id == updatedTransaction.id) updatedTransaction else t,
    ];
  }

  /// Helper to update budget spending
  void _updateBudgetSpending(String category, double amountDelta) {
    final walletNotifier = ref.read(walletProvider.notifier);
    final budgets = ref.read(walletProvider);
    
    // Find budget with matching category (case-insensitive)
    final budget = budgets.cast<dynamic>().firstWhere(
      (b) => b.title.toLowerCase() == category.toLowerCase(),
      orElse: () => null,
    );
    
    if (budget != null) {
      final updatedBudget = budget.copyWith(
        spentAmount: (budget.spentAmount + amountDelta).clamp(0.0, double.infinity),
      );
      walletNotifier.updateBudget(updatedBudget);
    }
  }

  /// Get transactions for a specific category
  List<Transaction> getTransactionsByCategory(String category) {
    return state.where((t) => 
      t.category.toLowerCase() == category.toLowerCase()
    ).toList();
  }

  /// Get transactions for a date range
  List<Transaction> getTransactionsByDateRange(DateTime start, DateTime end) {
    return state.where((t) => 
      t.date.isAfter(start.subtract(const Duration(days: 1))) && 
      t.date.isBefore(end.add(const Duration(days: 1)))
    ).toList();
  }

  /// Get recent transactions (last N days)
  List<Transaction> getRecentTransactions({int days = 30}) {
    final now = DateTime.now();
    final startDate = now.subtract(Duration(days: days));
    return getTransactionsByDateRange(startDate, now)
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Get this month's transactions
  List<Transaction> getThisMonthTransactions() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);
    return getTransactionsByDateRange(startOfMonth, endOfMonth);
  }

  /// Calculate total income
  double getTotalIncome() {
    return state
      .where((t) => t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);
  }

  /// Calculate total expenses
  double getTotalExpenses() {
    return state
      .where((t) => t.isExpense)
      .fold(0.0, (sum, t) => sum + t.amount.abs());
  }

  /// Get balance
  double getBalance() {
    return getTotalIncome() - getTotalExpenses();
  }
}

/// Provider for transactions
final transactionProvider = StateNotifierProvider<TransactionNotifier, List<Transaction>>((ref) {
  return TransactionNotifier(ref);
});

/// Provider for recent transactions
final recentTransactionsProvider = Provider<List<Transaction>>((ref) {
  final transactions = ref.watch(transactionProvider);
  final now = DateTime.now();
  final thirtyDaysAgo = now.subtract(const Duration(days: 30));
  
  return transactions
    .where((t) => t.date.isAfter(thirtyDaysAgo))
    .toList()
    ..sort((a, b) => b.date.compareTo(a.date));
});

/// Provider for this month's transactions
final thisMonthTransactionsProvider = Provider<List<Transaction>>((ref) {
  final transactions = ref.watch(transactionProvider);
  final now = DateTime.now();
  final startOfMonth = DateTime(now.year, now.month, 1);
  
  return transactions
    .where((t) => t.date.isAfter(startOfMonth.subtract(const Duration(days: 1))))
    .toList()
    ..sort((a, b) => b.date.compareTo(a.date));
});

/// Initial sample transactions based on budget data
final List<Transaction> _initialTransactions = [
  Transaction(
    id: '1',
    title: 'Monthly Salary',
    description: 'Monthly salary payment',
    amount: 15000.0,
    date: DateTime.now().subtract(const Duration(days: 1)),
    category: 'Income',
    icon: Icons.account_balance_wallet_rounded,
    iconColor: const Color(0xFF1A237E),
    iconBgColor: const Color(0xFF1A237E).withOpacity(0.1),
    type: TransactionType.income,
  ),
  Transaction(
    id: '2',
    title: 'Grocery Shopping',
    description: 'Weekly groceries',
    amount: -850.0,
    date: DateTime.now().subtract(const Duration(days: 2)),
    category: 'Food',
    icon: Icons.shopping_cart_rounded,
    iconColor: const Color(0xFFFF9800),
    iconBgColor: const Color(0xFFFF9800).withOpacity(0.1),
    type: TransactionType.expense,
  ),
  Transaction(
    id: '3',
    title: 'Gym Membership',
    description: 'Monthly subscription',
    amount: -500.0,
    date: DateTime.now().subtract(const Duration(days: 3)),
    category: 'Gym',
    icon: Icons.fitness_center_rounded,
    iconColor: const Color(0xFF9C27B0),
    iconBgColor: const Color(0xFF9C27B0).withOpacity(0.1),
    type: TransactionType.expense,
  ),
  Transaction(
    id: '4',
    title: 'Uber Ride',
    description: 'Transportation to work',
    amount: -250.0,
    date: DateTime.now().subtract(const Duration(days: 4)),
    category: 'Transportation',
    icon: Icons.directions_car_rounded,
    iconColor: const Color(0xFFF44336),
    iconBgColor: const Color(0xFFF44336).withOpacity(0.1),
    type: TransactionType.expense,
  ),
  Transaction(
    id: '5',
    title: 'Netflix',
    description: 'Streaming subscription',
    amount: -150.0,
    date: DateTime.now().subtract(const Duration(days: 5)),
    category: 'Entertainment',
    icon: Icons.movie_rounded,
    iconColor: const Color(0xFFE91E63),
    iconBgColor: const Color(0xFFE91E63).withOpacity(0.1),
    type: TransactionType.expense,
  ),
  Transaction(
    id: '6',
    title: 'Restaurant Dinner',
    description: 'Dinner with friends',
    amount: -500.0,
    date: DateTime.now().subtract(const Duration(days: 6)),
    category: 'Food',
    icon: Icons.restaurant_rounded,
    iconColor: const Color(0xFFFF9800),
    iconBgColor: const Color(0xFFFF9800).withOpacity(0.1),
    type: TransactionType.expense,
  ),
  Transaction(
    id: '7',
    title: 'Electricity Bill',
    description: 'Monthly utility',
    amount: -400.0,
    date: DateTime.now().subtract(const Duration(days: 7)),
    category: 'Utilities',
    icon: Icons.bolt_rounded,
    iconColor: const Color(0xFF4CAF50),
    iconBgColor: const Color(0xFF4CAF50).withOpacity(0.1),
    type: TransactionType.expense,
  ),
  Transaction(
    id: '8',
    title: 'Gas Station',
    description: 'Fuel for car',
    amount: -200.0,
    date: DateTime.now().subtract(const Duration(days: 8)),
    category: 'Transportation',
    icon: Icons.local_gas_station_rounded,
    iconColor: const Color(0xFFF44336),
    iconBgColor: const Color(0xFFF44336).withOpacity(0.1),
    type: TransactionType.expense,
  ),
  Transaction(
    id: '9',
    title: 'Clothing Store',
    description: 'New work clothes',
    amount: -800.0,
    date: DateTime.now().subtract(const Duration(days: 9)),
    category: 'Shopping',
    icon: Icons.shopping_bag_rounded,
    iconColor: const Color(0xFF673AB7),
    iconBgColor: const Color(0xFF673AB7).withOpacity(0.1),
    type: TransactionType.expense,
  ),
  Transaction(
    id: '10',
    title: 'Internet Bill',
    description: 'Monthly internet',
    amount: -250.0,
    date: DateTime.now().subtract(const Duration(days: 10)),
    category: 'Utilities',
    icon: Icons.wifi_rounded,
    iconColor: const Color(0xFF4CAF50),
    iconBgColor: const Color(0xFF4CAF50).withOpacity(0.1),
    type: TransactionType.expense,
  ),
  Transaction(
    id: '11',
    title: 'Cinema Tickets',
    description: 'Movie night',
    amount: -150.0,
    date: DateTime.now().subtract(const Duration(days: 11)),
    category: 'Entertainment',
    icon: Icons.local_movies_rounded,
    iconColor: const Color(0xFFE91E63),
    iconBgColor: const Color(0xFFE91E63).withOpacity(0.1),
    type: TransactionType.expense,
  ),
];
