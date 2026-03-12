import 'package:flutter/material.dart';

/// Model for expense data used in predictions
class ExpenseData {
  final DateTime date;
  final double amount;
  final String category;
  final String description;

  ExpenseData({
    required this.date,
    required this.amount,
    required this.category,
    required this.description,
  });
}

/// Result of budget overrun prediction
class OverrunPrediction {
  final bool willOverrun;
  final double confidence;
  final double projectedSpending;
  final double budgetLimit;
  final int daysRemaining;
  final String riskLevel; // 'low', 'medium', 'high'
  final String message;

  OverrunPrediction({
    required this.willOverrun,
    required this.confidence,
    required this.projectedSpending,
    required this.budgetLimit,
    required this.daysRemaining,
    required this.riskLevel,
    required this.message,
  });

  Color get riskColor {
    switch (riskLevel) {
      case 'high':
        return const Color(0xFFD32F2F);
      case 'medium':
        return const Color(0xFFFF9800);
      case 'low':
        return const Color(0xFF2E7D32);
      default:
        return Colors.grey;
    }
  }
}

/// Result of monthly forecast prediction
class MonthlyForecast {
  final double predictedAmount;
  final double confidence;
  final List<double> historicalData;
  final double trend; // positive = increasing, negative = decreasing
  final String trendDescription;

  MonthlyForecast({
    required this.predictedAmount,
    required this.confidence,
    required this.historicalData,
    required this.trend,
    required this.trendDescription,
  });
}

/// Result of category classification
class CategoryPrediction {
  final String category;
  final double confidence;
  final List<CategoryMatch> alternativeMatches;

  CategoryPrediction({
    required this.category,
    required this.confidence,
    required this.alternativeMatches,
  });
}

/// Individual category match with confidence score
class CategoryMatch {
  final String category;
  final double score;
  final IconData icon;

  CategoryMatch({
    required this.category,
    required this.score,
    required this.icon,
  });
}
