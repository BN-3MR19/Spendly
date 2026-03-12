import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';
import 'package:tspendly/features/main/widgets/budget_Card.dart';
import 'package:tspendly/features/main/widgets/headersection.dart';
import 'package:tspendly/widgets/navigationbar.dart';
import 'package:tspendly/widgets/transaction_item.dart';
import 'package:tspendly/features/wallet/providers/wallet_provider.dart';
import 'package:tspendly/features/transactions/providers/transaction_provider.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  @override
  Widget build(BuildContext context) {
    // Watch transactions from provider
    final transactions = ref.watch(recentTransactionsProvider);
    
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      body: Stack(
        children: [
          // Background gradient image
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Image.asset(
              'assets/images/mesh-gradient.png',
              fit: BoxFit.cover,
              height: 320,
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                const Headersection(),

                const BudgetCard(),

                // Transactions section
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          child: const Text(
                            'Transactions',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A2E),
                            ),
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Recent Transactions',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1A1A2E),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  context.go('/seeall');
                                },
                                child: const Text(
                                  'See all',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF397BBD),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),

                        // Transaction items from provider
                        if (transactions.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              'No transactions yet. Add expenses in the Wallet tab!',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          )
                        else
                          ...transactions.take(10).map((tx) => TransactionItem(
                            data: TransactionData(
                              title: tx.title,
                              subtitle: tx.description,
                              amount: tx.amount,
                              icon: tx.icon,
                              iconBgColor: tx.iconBgColor,
                              iconColor: tx.iconColor,
                            ),
                          )),

                        const SizedBox(height: 100),
                      ],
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
