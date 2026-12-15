import 'package:flutter/material.dart';
import '../../../config/theme.dart';

class RewardTransaction {
  final String title;
  final String date;
  final int points;
  final bool isEarned;

  RewardTransaction({
    required this.title,
    required this.date,
    required this.points,
    required this.isEarned,
  });
}

class RewardPointsScreen extends StatelessWidget {
  const RewardPointsScreen({super.key});

  static final List<RewardTransaction> _history = [
    RewardTransaction(
      title: 'Order #5001 Cash Bonus',
      date: '10 Aug 2026, 10:15 PM',
      points: 50,
      isEarned: true,
    ),
    RewardTransaction(
      title: 'Redeemed on Order #4998',
      date: '08 Aug 2026, 08:40 PM',
      points: 100,
      isEarned: false,
    ),
    RewardTransaction(
      title: 'First Paan App Signup Bonus',
      date: '01 Aug 2026, 12:00 PM',
      points: 250,
      isEarned: true,
    ),
    RewardTransaction(
      title: 'Review Reward for Chocolate Paan',
      date: '28 Jul 2026, 04:20 PM',
      points: 15,
      isEarned: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    const int totalPoints = 350;
    const double rupeeValue = 35.0; // 10 points = ₹1

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reward Points & Paan Cash'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Points Banner Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0B4D2C), Color(0xFF146B3A), Color(0xFF2E8B57)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryPaanGreen.withOpacity(0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Paan Coins Balance',
                            style: TextStyle(
                              color: Color(0xFFD1FAE5),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.stars, color: AppTheme.premiumGold, size: 30),
                              const SizedBox(width: 8),
                              Text(
                                '$totalPoints',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 34,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '(≈ ₹${rupeeValue.toStringAsFixed(0)})',
                                style: const TextStyle(
                                  color: AppTheme.premiumGold,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.premiumGold.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.premiumGold),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.workspace_premium, color: AppTheme.premiumGold, size: 16),
                            SizedBox(width: 4),
                            Text(
                              'GOLD MEMBER',
                              style: TextStyle(
                                color: AppTheme.premiumGold,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Divider(color: Colors.white24, height: 1),
                  const SizedBox(height: 14),
                  // Progress to next level
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Progress to Platinum Tier',
                            style: TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                          Text(
                            '350 / 500 Pts',
                            style: TextStyle(color: AppTheme.premiumGold, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: const LinearProgressIndicator(
                          value: 350 / 500,
                          backgroundColor: Colors.white24,
                          color: AppTheme.premiumGold,
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // How to Use Box
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppTheme.cardBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.lightbulb_outline, color: AppTheme.primaryPaanGreen),
                        SizedBox(width: 8),
                        Text(
                          'How Paan Cash Works',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildRuleRow(Icons.add_shopping_cart, 'Earn 5 Paan Coins for every ₹100 spent on orders.'),
                    _buildRuleRuleDivider(),
                    _buildRuleRow(Icons.card_giftcard, '10 Paan Coins = ₹1 Instant discount at checkout.'),
                    _buildRuleRuleDivider(),
                    _buildRuleRow(Icons.emoji_events, 'Platinum members enjoy 2x coins & zero delivery fees!'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Points Transaction History',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.mainText,
              ),
            ),
            const SizedBox(height: 12),

            ..._history.map((tx) {
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppTheme.cardBorder),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: tx.isEarned
                        ? AppTheme.primaryPaanGreen.withOpacity(0.12)
                        : AppTheme.offerDiscountRed.withOpacity(0.12),
                    child: Icon(
                      tx.isEarned ? Icons.arrow_downward : Icons.arrow_upward,
                      color: tx.isEarned ? AppTheme.primaryPaanGreen : AppTheme.offerDiscountRed,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    tx.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  subtitle: Text(
                    tx.date,
                    style: const TextStyle(fontSize: 11, color: AppTheme.secondaryText),
                  ),
                  trailing: Text(
                    '${tx.isEarned ? '+' : '-'}${tx.points} Coins',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: tx.isEarned ? AppTheme.primaryPaanGreen : AppTheme.offerDiscountRed,
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildRuleRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.secondaryGreen, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, color: AppTheme.mainText),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRuleRuleDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Divider(height: 1),
    );
  }
}
