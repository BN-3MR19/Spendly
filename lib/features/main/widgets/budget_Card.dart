import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tspendly/features/wallet/providers/wallet_provider.dart';

class BudgetCard extends ConsumerWidget {
  const BudgetCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgets = ref.watch(walletProvider);
    final monthlyIncome = ref.watch(monthlyIncomeProvider);
    
    // Calculate totals
    final totalSpent = budgets.fold<double>(0, (sum, budget) => sum + budget.spentAmount);
    final remaining = monthlyIncome - totalSpent;
    
    return Container(
      margin: const EdgeInsets.all(16),
      height: 220,
      width: 400,
      decoration: BoxDecoration(
        color: const Color(0xFF2F5D8C),
        borderRadius: BorderRadius.circular(28),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            // 🔹 Top Shape
            Positioned(
              top: -60,
              left: -80,
              child: Image.asset(
                "assets/images/shape_upper.png",
                width: 300,
                fit: BoxFit.cover,
              ),
            ),

            // 🔹 Bottom Shape
            Positioned(
              bottom: -100,
              left: -20,
              child: Image.asset(
                "assets/images/shape_down.png",
                width: 300,
                fit: BoxFit.cover,
              ),
            ),

            // 🔹 Content
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Remaining Budget",
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "\$${remaining.toStringAsFixed(2)}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          const Text(
                            "Income",
                            style: TextStyle(fontSize: 14, color: Colors.white),
                          ),
                          Text(
                            "\$${monthlyIncome.toStringAsFixed(0)}",
                            style: const TextStyle(
                              fontSize: 24,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text(
                            "Expenses",
                            style: TextStyle(fontSize: 14, color: Colors.white),
                          ),
                          Text(
                            "\$${totalSpent.toStringAsFixed(0)}",
                            style: const TextStyle(
                              fontSize: 24,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
