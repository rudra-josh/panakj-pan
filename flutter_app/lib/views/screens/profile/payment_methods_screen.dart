import 'package:flutter/material.dart';
import '../../../config/theme.dart';

class PaymentMethodItem {
  String id;
  String type; // 'UPI', 'WALLET', 'COD'
  String title;
  String subtitle;
  bool isDefault;
  IconData icon;

  PaymentMethodItem({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.isDefault,
    required this.icon,
  });
}

class PaymentHistoryItem {
  final int orderId;
  final String date;
  final double amount;
  final String method;
  final String status;
  final String? txRef;

  PaymentHistoryItem({
    required this.orderId,
    required this.date,
    required this.amount,
    required this.method,
    required this.status,
    this.txRef,
  });
}

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final List<PaymentMethodItem> _methods = [
    PaymentMethodItem(
      id: '1',
      type: 'UPI',
      title: 'Google Pay / PhonePe UPI',
      subtitle: 'buyer@okaxis',
      isDefault: true,
      icon: Icons.account_balance_wallet,
    ),
    PaymentMethodItem(
      id: '2',
      type: 'UPI',
      title: 'Paytm UPI',
      subtitle: '9825012345@paytm',
      isDefault: false,
      icon: Icons.qr_code_2,
    ),
    PaymentMethodItem(
      id: '3',
      type: 'COD',
      title: 'Cash / Scan QR on Delivery',
      subtitle: 'Pay exact cash or UPI QR code directly to delivery rider',
      isDefault: false,
      icon: Icons.payments_outlined,
    ),
  ];

  final List<PaymentHistoryItem> _history = [
    PaymentHistoryItem(
      orderId: 5001,
      date: '10 Aug 2026, 10:15 PM',
      amount: 180.00,
      method: 'ONLINE_UPI',
      status: 'PAID',
      txRef: 'UPI-PAAN-984321',
    ),
    PaymentHistoryItem(
      orderId: 5002,
      date: '10 Aug 2026, 10:20 PM',
      amount: 140.00,
      method: 'COD',
      status: 'PENDING',
      txRef: null,
    ),
    PaymentHistoryItem(
      orderId: 5003,
      date: '10 Aug 2026, 09:40 PM',
      amount: 250.00,
      method: 'ONLINE_UPI',
      status: 'PAID',
      txRef: 'UPI-DELIVERY-RIDER-5544',
    ),
  ];

  void _showAddUpiModal() {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '➕ Add New UPI ID',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                decoration: const InputDecoration(
                  labelText: 'UPI ID (e.g. mobile@upi)',
                  prefixIcon: Icon(Icons.payment, color: AppTheme.primaryPaanGreen),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final text = controller.text.trim();
                    if (text.isNotEmpty && text.contains('@')) {
                      setState(() {
                        _methods.add(
                          PaymentMethodItem(
                            id: DateTime.now().millisecondsSinceEpoch.toString(),
                            type: 'UPI',
                            title: 'New UPI ID',
                            subtitle: text,
                            isDefault: false,
                            icon: Icons.account_balance_wallet,
                          ),
                        );
                      });
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('New UPI method saved'),
                          backgroundColor: AppTheme.primaryPaanGreen,
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter a valid UPI ID (e.g. name@okaxis)'),
                          backgroundColor: AppTheme.offerDiscountRed,
                        ),
                      );
                    }
                  },
                  child: const Text('Save UPI Handle'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Payment Methods & History'),
          bottom: const TabBar(
            indicatorColor: AppTheme.premiumGold,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'Saved Payment Methods'),
              Tab(text: 'Payment History Log'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Saved Methods
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ..._methods.map((m) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: m.isDefault ? AppTheme.primaryPaanGreen : AppTheme.cardBorder,
                          width: m.isDefault ? 1.5 : 1,
                        ),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.primaryPaanGreen.withOpacity(0.1),
                          child: Icon(m.icon, color: AppTheme.primaryPaanGreen),
                        ),
                        title: Row(
                          children: [
                            Text(
                              m.title,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            if (m.isDefault) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryPaanGreen,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'DEFAULT',
                                  style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ],
                        ),
                        subtitle: Text(m.subtitle, style: const TextStyle(fontSize: 12)),
                        trailing: Radio<String>(
                          value: m.id,
                          groupValue: _methods.firstWhere((item) => item.isDefault, orElse: () => _methods.first).id,
                          activeColor: AppTheme.primaryPaanGreen,
                          onChanged: (val) {
                            setState(() {
                              for (var item in _methods) {
                                item.isDefault = (item.id == val);
                              }
                            });
                          },
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _showAddUpiModal,
                      icon: const Icon(Icons.add, color: AppTheme.primaryPaanGreen),
                      label: const Text('Add New UPI Handle'),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.primaryPaanGreen),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Tab 2: History Log
            ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _history.length,
              itemBuilder: (ctx, idx) {
                final item = _history[idx];
                final isPaid = item.status == 'PAID';
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Order #${item.orderId}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: isPaid
                                    ? AppTheme.successGreen.withOpacity(0.15)
                                    : AppTheme.statusPending.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                item.status,
                                style: TextStyle(
                                  color: isPaid ? AppTheme.successGreen : AppTheme.statusPending,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Payment: ${item.method}',
                              style: const TextStyle(fontSize: 13, color: AppTheme.secondaryText),
                            ),
                            Text(
                              '₹${item.amount.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.primaryPaanGreen,
                              ),
                            ),
                          ],
                        ),
                        if (item.txRef != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Ref: ${item.txRef}',
                            style: const TextStyle(fontSize: 11, color: AppTheme.secondaryText),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Text(
                          item.date,
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
