import '../models/prediction_models.dart';

/// Engine 1: Budget Overrun Predictor
/// Uses time-series forecasting with weighted trend model
class OverrunPredictor {
  /// Predicts if budget will be exceeded before month end
  /// 
  /// [currentSpending] - Total spent so far this month
  /// [budgetLimit] - Monthly budget limit
  /// [dailyExpenses] - List of daily expenses for current month
  /// [daysInMonth] - Total days in current month
  /// [currentDay] - Current day of month
  static OverrunPrediction predictOverrun({
    required double currentSpending,
    required double budgetLimit,
    required List<ExpenseData> dailyExpenses,
    required int daysInMonth,
    required int currentDay,
  }) {
    if (currentDay >= daysInMonth) {
      return OverrunPrediction(
        willOverrun: currentSpending > budgetLimit,
        confidence: 1.0,
        projectedSpending: currentSpending,
        budgetLimit: budgetLimit,
        daysRemaining: 0,
        riskLevel: currentSpending > budgetLimit ? 'high' : 'low',
        message: 'Month has ended',
      );
    }

    final daysRemaining = daysInMonth - currentDay;
    
    // Calculate daily spending rate with weighted average
    final dailyRate = _calculateWeightedDailyRate(dailyExpenses, currentDay);
    
    // Project spending to end of month
    final projectedSpending = currentSpending + (dailyRate * daysRemaining);
    
    // Calculate confidence based on data consistency
    final confidence = _calculateConfidence(dailyExpenses, dailyRate);
    
    // Determine if will overrun
    final willOverrun = projectedSpending > budgetLimit;
    
    // Calculate risk level
    final overrunPercentage = (projectedSpending / budgetLimit) * 100;
    String riskLevel;
    String message;
    
    if (overrunPercentage >= 100) {
      riskLevel = 'high';
      message = 'High risk! You\'re projected to exceed budget by \$${(projectedSpending - budgetLimit).toStringAsFixed(2)}';
    } else if (overrunPercentage >= 85) {
      riskLevel = 'medium';
      message = 'Medium risk. You\'re on track to use ${overrunPercentage.toStringAsFixed(1)}% of your budget';
    } else {
      riskLevel = 'low';
      message = 'Looking good! You\'re on track to stay within budget';
    }

    return OverrunPrediction(
      willOverrun: willOverrun,
      confidence: confidence,
      projectedSpending: projectedSpending,
      budgetLimit: budgetLimit,
      daysRemaining: daysRemaining,
      riskLevel: riskLevel,
      message: message,
    );
  }

  /// Calculate weighted daily spending rate
  /// Recent days have higher weight
  static double _calculateWeightedDailyRate(
    List<ExpenseData> expenses,
    int currentDay,
  ) {
    if (expenses.isEmpty) return 0.0;

    // Group expenses by day
    final Map<int, double> dailyTotals = {};
    for (var expense in expenses) {
      final day = expense.date.day;
      dailyTotals[day] = (dailyTotals[day] ?? 0.0) + expense.amount;
    }

    // Calculate weighted average (recent days have more weight)
    double weightedSum = 0.0;
    double totalWeight = 0.0;

    dailyTotals.forEach((day, amount) {
      // Weight increases linearly: more recent = higher weight
      final weight = day / currentDay;
      weightedSum += amount * weight;
      totalWeight += weight;
    });

    return totalWeight > 0 ? weightedSum / totalWeight : 0.0;
  }

  /// Calculate confidence score based on data consistency
  static double _calculateConfidence(
    List<ExpenseData> expenses,
    double avgRate,
  ) {
    if (expenses.isEmpty || avgRate == 0) return 0.5;

    // Group by day and calculate variance
    final Map<int, double> dailyTotals = {};
    for (var expense in expenses) {
      final day = expense.date.day;
      dailyTotals[day] = (dailyTotals[day] ?? 0.0) + expense.amount;
    }

    if (dailyTotals.length < 3) return 0.6; // Low confidence with limited data

    // Calculate standard deviation
    final values = dailyTotals.values.toList();
    final mean = values.reduce((a, b) => a + b) / values.length;
    final variance = values.map((v) => (v - mean) * (v - mean)).reduce((a, b) => a + b) / values.length;
    final stdDev = variance > 0 ? variance : 0.0;

    // Lower variance = higher confidence
    // Normalize confidence between 0.5 and 0.95
    final coefficientOfVariation = mean > 0 ? stdDev / mean : 1.0;
    final confidence = 0.95 - (coefficientOfVariation * 0.45).clamp(0.0, 0.45);
    
    return confidence.clamp(0.5, 0.95);
  }
}
