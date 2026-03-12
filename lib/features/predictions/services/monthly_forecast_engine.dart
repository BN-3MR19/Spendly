import 'dart:math';
import '../models/prediction_models.dart';

/// Engine 2: Monthly Forecast Engine
/// Uses Linear Regression for next month expense prediction
class MonthlyForecastEngine {
  /// Predicts next month's total expenses using linear regression
  /// 
  /// [monthlyExpenses] - List of total expenses for past months
  /// (Index 0 = oldest month, Last index = current/most recent month)
  static MonthlyForecast predictNextMonth(List<double> monthlyExpenses) {
    if (monthlyExpenses.isEmpty) {
      return MonthlyForecast(
        predictedAmount: 0.0,
        confidence: 0.0,
        historicalData: [],
        trend: 0.0,
        trendDescription: 'No data available',
      );
    }

    if (monthlyExpenses.length == 1) {
      return MonthlyForecast(
        predictedAmount: monthlyExpenses[0],
        confidence: 0.5,
        historicalData: monthlyExpenses,
        trend: 0.0,
        trendDescription: 'Insufficient data for trend analysis',
      );
    }

    // Perform simple linear regression
    final regression = _linearRegression(monthlyExpenses);
    
    // Predict next month (one step ahead)
    final nextMonthIndex = monthlyExpenses.length;
    final prediction = regression.slope * nextMonthIndex + regression.intercept;
    
    // Ensure prediction is non-negative
    final predictedAmount = max(0.0, prediction);
    
    // Calculate confidence based on R-squared
    final confidence = regression.rSquared.clamp(0.5, 0.95);
    
    // Determine trend
    final trend = regression.slope;
    final trendDescription = _describeTrend(trend, monthlyExpenses);

    return MonthlyForecast(
      predictedAmount: predictedAmount,
      confidence: confidence,
      historicalData: monthlyExpenses,
      trend: trend,
      trendDescription: trendDescription,
    );
  }

  /// Perform linear regression on time series data
  static _RegressionResult _linearRegression(List<double> values) {
    final n = values.length;
    
    // X values are time indices: 0, 1, 2, ...
    double sumX = 0;
    double sumY = 0;
    double sumXY = 0;
    double sumX2 = 0;
    double sumY2 = 0;

    for (int i = 0; i < n; i++) {
      final x = i.toDouble();
      final y = values[i];
      
      sumX += x;
      sumY += y;
      sumXY += x * y;
      sumX2 += x * x;
      sumY2 += y * y;
    }

    // Calculate slope (m) and intercept (b)
    // Formula: m = (n*Σxy - Σx*Σy) / (n*Σx² - (Σx)²)
    final numerator = (n * sumXY) - (sumX * sumY);
    final denominator = (n * sumX2) - (sumX * sumX);
    
    final slope = denominator != 0 ? numerator / denominator : 0.0;
    final intercept = (sumY - (slope * sumX)) / n;

    // Calculate R-squared (coefficient of determination)
    final meanY = sumY / n;
    double ssTotal = 0;
    double ssResidual = 0;

    for (int i = 0; i < n; i++) {
      final x = i.toDouble();
      final y = values[i];
      final predicted = slope * x + intercept;
      
      ssTotal += (y - meanY) * (y - meanY);
      ssResidual += (y - predicted) * (y - predicted);
    }

    final rSquared = ssTotal != 0 ? 1 - (ssResidual / ssTotal) : 0.0;

    return _RegressionResult(
      slope: slope,
      intercept: intercept,
      rSquared: rSquared.clamp(0.0, 1.0),
    );
  }

  /// Describe the spending trend in user-friendly language
  static String _describeTrend(double slope, List<double> data) {
    if (data.length < 2) return 'Insufficient data';

    final avgExpense = data.reduce((a, b) => a + b) / data.length;
    final percentageChange = avgExpense > 0 ? (slope / avgExpense) * 100 : 0;

    if (percentageChange.abs() < 5) {
      return 'Your spending is stable';
    } else if (percentageChange > 15) {
      return 'Your spending is increasing significantly';
    } else if (percentageChange > 5) {
      return 'Your spending is gradually increasing';
    } else if (percentageChange < -15) {
      return 'Your spending is decreasing significantly';
    } else {
      return 'Your spending is gradually decreasing';
    }
  }

  /// Exponential Smoothing (Alternative method for comparison)
  /// Alpha controls smoothing: 0 < alpha < 1
  /// Higher alpha = more weight on recent data
  static double exponentialSmoothing(
    List<double> data, {
    double alpha = 0.3,
  }) {
    if (data.isEmpty) return 0.0;
    if (data.length == 1) return data[0];

    double smoothed = data[0];
    
    for (int i = 1; i < data.length; i++) {
      smoothed = alpha * data[i] + (1 - alpha) * smoothed;
    }

    return smoothed;
  }
}

/// Helper class for regression results
class _RegressionResult {
  final double slope;
  final double intercept;
  final double rSquared;

  _RegressionResult({
    required this.slope,
    required this.intercept,
    required this.rSquared,
  });
}
