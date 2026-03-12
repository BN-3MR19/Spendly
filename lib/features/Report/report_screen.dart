import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../wallet/providers/wallet_provider.dart';
import '../predictions/providers/predictions_provider.dart';

class ReportScreen extends ConsumerWidget {
  const ReportScreen({super.key});

  List<SmartTip> _generateSmartTips(WidgetRef ref) {
    final budgets = ref.watch(walletProvider);
    final predictions = ref.watch(predictionsProvider);
    final tips = <SmartTip>[];

    // Analyze each budget
    for (var budget in budgets) {
      if (budget.limitAmount > 0) {
        final percentUsed = (budget.spentAmount / budget.limitAmount) * 100;
        
        if (percentUsed >= 90) {
          tips.add(SmartTip(
            icon: Icons.warning_amber_rounded,
            iconColor: const Color(0xFFD32F2F),
            title: '${budget.title} Budget Alert',
            description: 'You\'ve used ${percentUsed.toStringAsFixed(0)}% of your ${budget.title} budget (\$${budget.spentAmount.toStringAsFixed(0)} / \$${budget.limitAmount.toStringAsFixed(0)})',
            recommendation: 'Consider reducing ${budget.title.toLowerCase()} expenses or adjusting your budget limit.',
            priority: TipPriority.high,
          ));
        } else if (percentUsed >= 75) {
          tips.add(SmartTip(
            icon: Icons.info_outline,
            iconColor: const Color(0xFFFF9800),
            title: '${budget.title} Tracking Well',
            description: 'You\'ve used ${percentUsed.toStringAsFixed(0)}% of your ${budget.title} budget.',
            recommendation: 'You\'re on track! Monitor spending to stay within budget.',
            priority: TipPriority.medium,
          ));
        } else if (percentUsed < 50 && budget.spentAmount > 0) {
          tips.add(SmartTip(
            icon: Icons.check_circle_outline,
            iconColor: const Color(0xFF2E7D32),
            title: '${budget.title} Under Control',
            description: 'Great! Only ${percentUsed.toStringAsFixed(0)}% used.',
            recommendation: 'Keep up the good spending habits!',
            priority: TipPriority.low,
          ));
        }
      }
    }

    // AI-powered budget overrun prediction tip
    if (predictions.overrunPrediction != null) {
      final overrun = predictions.overrunPrediction!;
      if (overrun.willOverrun && overrun.riskLevel == 'high') {
        tips.add(SmartTip(
          icon: Icons.psychology_rounded,
          iconColor: const Color(0xFF6366F1),
          title: 'AI Prediction: Budget Risk',
          description: 'Based on your spending patterns, you may exceed your budget before month-end.',
          recommendation: 'Review the Insights tab for detailed predictions and recommended daily spending limits.',
          priority: TipPriority.high,
        ));
      }
    }

    // Monthly forecast tip
    if (predictions.monthlyForecast != null) {
      final forecast = predictions.monthlyForecast!;
      if (forecast.trend > 50) {
        tips.add(SmartTip(
          icon: Icons.trending_up,
          iconColor: const Color(0xFFFF9800),
          title: 'Spending Trend Increasing',
          description: 'Your spending is trending upward. ${forecast.trendDescription}',
          recommendation: 'Review recurring expenses and identify areas to cut back.',
          priority: TipPriority.medium,
        ));
      } else if (forecast.trend < -50) {
        tips.add(SmartTip(
          icon: Icons.trending_down,
          iconColor: const Color(0xFF2E7D32),
          title: 'Great Progress!',
          description: 'Your spending is decreasing. ${forecast.trendDescription}',
          recommendation: 'Excellent! Continue your cost-saving strategies.',
          priority: TipPriority.low,
        ));
      }
    }

    // Sort by priority
    tips.sort((a, b) => b.priority.index.compareTo(a.priority.index));
    
    return tips;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgets = ref.watch(walletProvider);
    final smartTips = _generateSmartTips(ref);
    
    double totalSpent = 0.0;
    double totalLimit = 0.0;
    
    for (var budget in budgets) {
      totalSpent += budget.spentAmount;
      totalLimit += budget.limitAmount;
    }
    
    final overallProgress = totalLimit > 0 ? (totalSpent / totalLimit) : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverAppBar(
              floating: true,
              backgroundColor: const Color(0xFF397BBD),
              expandedHeight: 100,
              flexibleSpace: FlexibleSpaceBar(
                title: const Text(
                  'Smart Report',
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
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // AI Badge
                  Container(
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
                            Icons.auto_awesome,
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
                                'AI-Powered Insights',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${smartTips.length} personalized tips',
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
                  ),
                  const SizedBox(height: 20),

                  // Overall Summary Card
                  Container(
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
                        const Text(
                          'Overall Financial Health',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Total Spent',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '\$${totalSpent.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF397BBD),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Total Budget',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '\$${totalLimit.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: overallProgress.clamp(0.0, 1.0),
                            minHeight: 12,
                            backgroundColor: Colors.grey.shade200,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              overallProgress >= 0.9
                                  ? const Color(0xFFD32F2F)
                                  : overallProgress >= 0.75
                                      ? const Color(0xFFFF9800)
                                      : const Color(0xFF2E7D32),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${(overallProgress * 100).toStringAsFixed(1)}% of total budget used',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Smart Tips Section
                  const Text(
                    'Smart Recommendations',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (smartTips.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 48,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'All looks good!',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Add budgets in Wallet tab for personalized tips.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  else
                    ...smartTips.map((tip) => _buildTipCard(tip)),

                  const SizedBox(height: 100),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipCard(SmartTip tip) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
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
        border: Border.all(
          color: tip.priority == TipPriority.high
              ? const Color(0xFFD32F2F).withOpacity(0.3)
              : Colors.transparent,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: tip.iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  tip.icon,
                  color: tip.iconColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  tip.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (tip.priority == TipPriority.high)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD32F2F).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'URGENT',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD32F2F),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            tip.description,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F7FA),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  size: 18,
                  color: Colors.grey.shade700,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tip.recommendation,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SmartTip {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final String recommendation;
  final TipPriority priority;

  SmartTip({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.recommendation,
    required this.priority,
  });
}

enum TipPriority {
  low,
  medium,
  high,
}
