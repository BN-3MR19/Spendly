import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/wallet_provider.dart';

class PlanTab extends ConsumerStatefulWidget {
  const PlanTab({Key? key}) : super(key: key);

  @override
  ConsumerState<PlanTab> createState() => _PlanTabState();
}

class _PlanTabState extends ConsumerState<PlanTab> {
  @override
  Widget build(BuildContext context) {
    final budgets = ref.watch(walletProvider);
    final monthlyIncome = ref.watch(monthlyIncomeProvider);
    
    // Calculate totals
    final totalBudget = budgets.fold<double>(0, (sum, budget) => sum + budget.limitAmount);
    final totalSpent = budgets.fold<double>(0, (sum, budget) => sum + budget.spentAmount);
    final remaining = monthlyIncome - totalSpent;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Income & Budget Summary Card
            Card(
              elevation: 3,
              margin: const EdgeInsets.only(bottom: 24.0),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [const Color(0xFF0D3B66), const Color(0xFF1565C0)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16.0),
                ),
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Monthly Overview',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20.0),
                    
                    // Monthly Income
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8.0),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 20.0),
                            ),
                            const SizedBox(width: 12.0),
                            const Text(
                              'Monthly Income',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14.0,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '\$${monthlyIncome.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    
                    const Divider(color: Colors.white30, height: 32.0),
                    
                    // Total Budget
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8.0),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              child: const Icon(Icons.pie_chart, color: Colors.white, size: 20.0),
                            ),
                            const SizedBox(width: 12.0),
                            const Text(
                              'Total Budget',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14.0,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '\$${totalBudget.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16.0),
                    
                    // Total Spent
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8.0),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              child: const Icon(Icons.trending_down, color: Colors.white, size: 20.0),
                            ),
                            const SizedBox(width: 12.0),
                            const Text(
                              'Total Spent',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14.0,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '\$${totalSpent.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 18.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    
                    const Divider(color: Colors.white30, height: 32.0),
                    
                    // Remaining
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8.0),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              child: const Icon(Icons.savings, color: Colors.white, size: 20.0),
                            ),
                            const SizedBox(width: 12.0),
                            const Text(
                              'Remaining',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14.0,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '\$${remaining.toStringAsFixed(0)}',
                          style: TextStyle(
                            color: remaining >= 0 ? Colors.greenAccent : Colors.redAccent,
                            fontSize: 20.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // Budget Categories Title
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Row(
                children: [
                  const Icon(Icons.category, color: Color(0xFF0D3B66)),
                  const SizedBox(width: 8.0),
                  Text(
                    'Budget Categories',
                    style: TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
            ),
            
            ...budgets.map((budget) {
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16.0),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        budget.title == 'Education' ? 'Edit Current Budget' : 'Set Limit',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0),
                      ),
                      const SizedBox(height: 8.0),
                      TextField(
                        decoration: InputDecoration(
                          hintText: 'Enter the title',
                          hintStyle: TextStyle(color: Colors.grey[400]),
                          filled: true,
                          fillColor: Colors.grey[50],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
            const SizedBox(height: 32.0),
            ElevatedButton(
              onPressed: () {
                // Confirm logic here
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D3B66), // Dark blue per design
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 48.0, vertical: 16.0),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.0)),
              ),
              child: const Text('Confirm', style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 32.0),
          ],
        ),
      ),
    );
  }
}
