import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../providers/predictions_provider.dart';
import '../models/prediction_models.dart';
import '../../wallet/providers/wallet_provider.dart';

class FutureInsightsScreen extends ConsumerStatefulWidget {
  const FutureInsightsScreen({super.key});

  @override
  ConsumerState<FutureInsightsScreen> createState() => _FutureInsightsScreenState();
}

class _FutureInsightsScreenState extends ConsumerState<FutureInsightsScreen> {
  @override
  void initState() {
    super.initState();
    // Generate predictions with sample data on screen load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPredictions();
    });
  }

  void _loadPredictions() {
    // Get actual budget data from wallet provider
    final budgets = ref.read(walletProvider);
    
    // Calculate total current spending and total budget limit
    double totalSpent = 0.0;
    double totalLimit = 0.0;
    
    for (var budget in budgets) {
      totalSpent += budget.spentAmount;
      totalLimit += budget.limitAmount;
    }
    
    // Generate mock expenses based on actual budget data
    // In a real app, you would have a transaction history provider
    final currentMonthExpenses = _generateExpensesFromBudgets(budgets);

    // Generate historical data based on current spending patterns
    // Simulating past 6 months with slight variations
    final historicalData = [
      totalSpent * 0.75, // 6 months ago (75% of current)
      totalSpent * 0.82, // 5 months ago
      totalSpent * 0.88, // 4 months ago
      totalSpent * 0.93, // 3 months ago
      totalSpent * 0.97, // 2 months ago
      totalSpent * 1.02, // Last month
    ];

    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    
    ref.read(predictionsProvider.notifier).generatePredictions(
      currentSpending: totalSpent,
      budgetLimit: totalLimit,
      currentMonthExpenses: currentMonthExpenses,
      historicalMonthlyExpenses: historicalData,
      daysInMonth: daysInMonth,
      currentDay: now.day,
    );
  }

  // Generate expense data from budget categories
  List<ExpenseData> _generateExpensesFromBudgets(budgets) {
    final now = DateTime.now();
    final expenses = <ExpenseData>[];
    
    // Distribute each budget's spending across the month
    for (var budget in budgets) {
      if (budget.spentAmount > 0) {
        // Create 3-5 expenses per category spread across the month
        final numExpenses = 3 + (budget.spentAmount ~/ 1000).clamp(0, 3);
        final avgExpense = budget.spentAmount / numExpenses;
        
        for (int i = 0; i < numExpenses; i++) {
          final daysAgo = (now.day * (i + 1) / (numExpenses + 1)).round();
          expenses.add(ExpenseData(
            date: DateTime(now.year, now.month, now.day - daysAgo + 1),
            amount: avgExpense * (0.8 + (i * 0.1)), // Vary amounts slightly
            category: budget.title.toLowerCase(),
            description: '${budget.title} expense',
          ));
        }
      }
    }
    
    // Sort by date
    expenses.sort((a, b) => a.date.compareTo(b.date));
    return expenses;
  }

  @override
  Widget build(BuildContext context) {
    final predictionsState = ref.watch(predictionsProvider);
    final budgets = ref.watch(walletProvider); // Watch for changes

    // Reload predictions when budgets change
    ref.listen(walletProvider, (previous, next) {
      if (previous != next) {
        _loadPredictions();
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar(
              floating: true,
              backgroundColor: const Color(0xFF397BBD),
              expandedHeight: 100,
              flexibleSpace: FlexibleSpaceBar(
                title: const Text(
                  'Future Insights',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                centerTitle: false,
                titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              ),
            ),

            // Content
            if (predictionsState.isLoading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (predictionsState.error != null)
              SliverFillRemaining(
                child: Center(
                  child: Text(
                    predictionsState.error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // AI Badge
                    _buildAIBadge(),
                    const SizedBox(height: 20),

                    // Data Source Info Card
                    _buildDataSourceCard(),
                    const SizedBox(height: 16),

                    // Budget Overrun Prediction Card
                    if (predictionsState.overrunPrediction != null)
                      _buildOverrunCard(predictionsState.overrunPrediction!),
                    const SizedBox(height: 16),

                    // Monthly Forecast Card
                    if (predictionsState.monthlyForecast != null)
                      _buildForecastCard(predictionsState.monthlyForecast!),
                    const SizedBox(height: 16),

                    // Smart Category Demo Card
                    _buildCategoryDemoCard(),
                    const SizedBox(height: 16),

                    // Info Card
                    _buildInfoCard(),
                  ]),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAIBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF6366F1),
            const Color(0xFF8B5CF6),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.psychology,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AI-Powered Predictions',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Using time-series forecasting & ML classification',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverrunCard(OverrunPrediction prediction) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.trending_up,
                color: prediction.riskColor,
                size: 28,
              ),
              const SizedBox(width: 12),
              const Text(
                'Budget Overrun Risk',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Risk indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: prediction.riskColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _getRiskIcon(prediction.riskLevel),
                  color: prediction.riskColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  '${prediction.riskLevel.toUpperCase()} RISK',
                  style: TextStyle(
                    color: prediction.riskColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Message
          Text(
            prediction.message,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),

          // Stats
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Projected',
                  '\$${prediction.projectedSpending.toStringAsFixed(2)}',
                  Icons.attach_money,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  'Budget',
                  '\$${prediction.budgetLimit.toStringAsFixed(2)}',
                  Icons.account_balance_wallet,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  'Days Left',
                  '${prediction.daysRemaining}',
                  Icons.calendar_today,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Confidence
          Row(
            children: [
              const Text(
                'Confidence: ',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              Text(
                '${(prediction.confidence * 100).toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF397BBD),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildForecastCard(MonthlyForecast forecast) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                forecast.trend >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                color: forecast.trend >= 0 
                    ? const Color(0xFFFF9800) 
                    : const Color(0xFF2E7D32),
                size: 28,
              ),
              const SizedBox(width: 12),
              const Text(
                'Next Month Forecast',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Predicted amount
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF397BBD).withOpacity(0.1),
                  const Color(0xFF397BBD).withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Text(
                  'Predicted Spending',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '\$${forecast.predictedAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF397BBD),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Trend description
          Text(
            forecast.trendDescription,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),

          // Confidence
          Row(
            children: [
              const Text(
                'Confidence: ',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              Text(
                '${(forecast.confidence * 100).toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF397BBD),
                ),
              ),
              const Spacer(),
              Text(
                'Based on ${forecast.historicalData.length} months',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryDemoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.category,
                color: Color(0xFF8B5CF6),
                size: 28,
              ),
              const SizedBox(width: 12),
              const Text(
                'Smart Category Detection',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'AI automatically categorizes your expenses using NLP and fuzzy matching.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          _buildCategoryExample('Netflix subscription', 'entertainment'),
          _buildCategoryExample('Uber to airport', 'transport'),
          _buildCategoryExample('Amazon purchase', 'shopping'),
        ],
      ),
    );
  }

  Widget _buildCategoryExample(String description, String category) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FA),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              description,
              style: const TextStyle(fontSize: 13),
            ),
          ),
          const Icon(Icons.arrow_forward, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF8B5CF6).withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              category,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF8B5CF6),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline,
            color: Color(0xFF397BBD),
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Predictions improve with more transaction data. Keep tracking your expenses!',
              style: TextStyle(
                fontSize: 13,
                color: Colors.blue.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  IconData _getRiskIcon(String riskLevel) {
    switch (riskLevel) {
      case 'high':
        return Icons.warning;
      case 'medium':
        return Icons.info;
      case 'low':
        return Icons.check_circle;
      default:
        return Icons.help;
    }
  }

  Widget _buildDataSourceCard() {
    final budgets = ref.watch(walletProvider);
    double totalSpent = 0.0;
    double totalLimit = 0.0;
    
    for (var budget in budgets) {
      totalSpent += budget.spentAmount;
      totalLimit += budget.limitAmount;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.account_balance_wallet,
                color: const Color(0xFF397BBD),
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Analyzing Your Budgets',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Total Spent: \$${totalSpent.toStringAsFixed(2)} / \$${totalLimit.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF397BBD),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: budgets.map((budget) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F7FA),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(budget.icon, size: 14, color: Colors.grey.shade700),
                    const SizedBox(width: 6),
                    Text(
                      budget.title,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '\$${budget.spentAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF397BBD),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
