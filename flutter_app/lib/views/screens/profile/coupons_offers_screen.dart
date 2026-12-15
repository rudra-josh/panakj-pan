import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../config/theme.dart';

class CouponModel {
  final String code;
  final String title;
  final String description;
  final String discountText;
  final String minOrderText;
  final String expiryDate;
  final IconData icon;

  CouponModel({
    required this.code,
    required this.title,
    required this.description,
    required this.discountText,
    required this.minOrderText,
    required this.expiryDate,
    required this.icon,
  });
}

class CouponsOffersScreen extends StatelessWidget {
  const CouponsOffersScreen({super.key});

  static final List<CouponModel> _coupons = [
    CouponModel(
      code: 'MEETHA20',
      title: '20% OFF Royal Meetha Paan',
      description: 'Get flat 20% discount on all Royal Shahi & Banarasi Meetha Paan items.',
      discountText: '20% OFF',
      minOrderText: 'Min Order: ₹120',
      expiryDate: 'Expires 31 Aug 2026',
      icon: Icons.local_florist,
    ),
    CouponModel(
      code: 'PAANFIRST',
      title: 'FREE Superfast Delivery',
      description: 'Zero delivery fee anywhere in Botad city for your doorstep Paan order.',
      discountText: 'FREE DELIVERY',
      minOrderText: 'Min Order: ₹99',
      expiryDate: 'Expires 15 Sep 2026',
      icon: Icons.delivery_dining,
    ),
    CouponModel(
      code: 'CHOCLOVER',
      title: '₹30 Instant Cashback',
      description: 'Valid on Belgian Chocolate Paan and Dessert Boxes.',
      discountText: '₹30 OFF',
      minOrderText: 'Min Order: ₹150',
      expiryDate: 'Expires 30 Aug 2026',
      icon: Icons.cake,
    ),
    CouponModel(
      code: 'ROYALGOLD',
      title: '15% Paan Cash Back',
      description: 'Earn 15% extra Paan Coins on orders paid via UPI.',
      discountText: '15% CASHBACK',
      minOrderText: 'Min Order: ₹200',
      expiryDate: 'Expires 31 Dec 2026',
      icon: Icons.monetization_on,
    ),
  ];

  void _copyCouponCode(BuildContext context, String code) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Text('Coupon code "$code" copied to clipboard!'),
          ],
        ),
        backgroundColor: AppTheme.primaryPaanGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coupons & Offers'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Promo Header Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryDarkGreen, AppTheme.primaryPaanGreen],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryPaanGreen.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.premiumGold.withOpacity(0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.premiumGold, width: 1.5),
                    ),
                    child: const Icon(Icons.local_offer, color: AppTheme.premiumGold, size: 32),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Paan Savings Hub',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Copy promo codes below & apply at checkout for extra savings!',
                          style: TextStyle(
                            color: Color(0xFFE2E8F0),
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

            const Text(
              'Active Discount Coupons',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.mainText,
              ),
            ),
            const SizedBox(height: 12),

            ..._coupons.map((coupon) {
              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: AppTheme.cardBorder),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryPaanGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(coupon.icon, color: AppTheme.primaryPaanGreen, size: 24),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  coupon.title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.mainText,
                                  ),
                                ),
                                Text(
                                  coupon.description,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Dashed Code Pill
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryPaanGreen.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppTheme.primaryPaanGreen.withOpacity(0.4),
                                style: BorderStyle.solid,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.confirmation_number_outlined, color: AppTheme.primaryPaanGreen, size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  coupon.code,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    color: AppTheme.primaryPaanGreen,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Copy Code Button
                          ElevatedButton.icon(
                            onPressed: () => _copyCouponCode(context, coupon.code),
                            icon: const Icon(Icons.copy, size: 14),
                            label: const Text('COPY CODE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryPaanGreen,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            coupon.minOrderText,
                            style: const TextStyle(fontSize: 11, color: AppTheme.secondaryText, fontWeight: FontWeight.w500),
                          ),
                          Text(
                            coupon.expiryDate,
                            style: const TextStyle(fontSize: 11, color: AppTheme.offerDiscountRed, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
