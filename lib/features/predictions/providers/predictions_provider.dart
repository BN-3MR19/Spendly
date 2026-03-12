import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/prediction_models.dart';
import '../services/overrun_predictor.dart';
import '../services/monthly_forecast_engine.dart';
import '../services/category_classifier.dart';

/// Provider for predictions state
final predictionsProvider = StateNotifierProvider<PredictionsNotifier, PredictionsState>(
  (ref) => PredictionsNotifier(),
);

/// State class for all predictions
class PredictionsState {
  final OverrunPrediction? overrunPrediction;
  final MonthlyForecast? monthlyForecast;
  final bool isLoading;
  final String? error;

  PredictionsState({
    this.overrunPrediction,
    this.monthlyForecast,
    this.isLoading = false,
    this.error,
  });

  PredictionsState copyWith({
    OverrunPrediction? overrunPrediction,
    MonthlyForecast? monthlyForecast,
    bool? isLoading,
    String? error,
  }) {
    return PredictionsState(
      overrunPrediction: overrunPrediction ?? this.overrunPrediction,
      monthlyForecast: monthlyForecast ?? this.monthlyForecast,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

/// Notifier for managing predictions
class PredictionsNotifier extends StateNotifier<PredictionsState> {
  PredictionsNotifier() : super(PredictionsState());

  /// Generate all predictions based on current data
  void generatePredictions({
    required double currentSpending,
    required double budgetLimit,
    required List<ExpenseData> currentMonthExpenses,
    required List<double> historicalMonthlyExpenses,
    required int daysInMonth,
    required int currentDay,
  }) {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Generate budget overrun prediction
      final overrun = OverrunPredictor.predictOverrun(
        currentSpending: currentSpending,
        budgetLimit: budgetLimit,
        dailyExpenses: currentMonthExpenses,
        daysInMonth: daysInMonth,
        currentDay: currentDay,
      );

      // Generate monthly forecast
      final forecast = MonthlyForecastEngine.predictNextMonth(
        historicalMonthlyExpenses,
      );

      state = state.copyWith(
        overrunPrediction: overrun,
        monthlyForecast: forecast,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to generate predictions: ${e.toString()}',
      );
    }
  }

  /// Predict category for a transaction description
  CategoryPrediction predictCategory(String description) {
    return CategoryClassifier.predictCategory(description);
  }

  /// Reset predictions
  void reset() {
    state = PredictionsState();
  }
}
