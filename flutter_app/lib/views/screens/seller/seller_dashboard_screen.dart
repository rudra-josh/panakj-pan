import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../config/theme.dart';
import '../../../models/order.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/order_provider.dart';
import '../../../providers/product_provider.dart';

class SellerDashboardScreen extends StatefulWidget {
  const SellerDashboardScreen({super.key});

  @override
  State<SellerDashboardScreen> createState() => _SellerDashboardScreenState();
}

class _SellerDashboardScreenState extends State<SellerDashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _passcodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _passcodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);

    // Passcode Login Gate if not authenticated
    if (!auth.isAuthenticated || (auth.user?.role != 'seller' && auth.user?.role != 'admin')) {
      return _buildPasscodeLoginGate(context, auth);
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Pankaj Paan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(
              'Seller Merchant Portal',
              style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.8)),
            ),
          ],
        ),
        actions: [
          // Store Status Toggle Switch
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(
              children: [
                Text(
                  orderProvider.isShopOpen ? 'STORE OPEN' : 'STORE CLOSED',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: orderProvider.isShopOpen ? Colors.greenAccent : Colors.redAccent,
                  ),
                ),
                Switch(
                  value: orderProvider.isShopOpen,
                  activeColor: Colors.greenAccent,
                  inactiveThumbColor: Colors.redAccent,
                  onChanged: (val) => orderProvider.toggleShopStatus(val),
                ),
              ],
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.accentGold,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: [
            Tab(
              icon: Badge(
                label: Text('${orderProvider.kdsOrders.length}'),
                isLabelVisible: orderProvider.kdsOrders.isNotEmpty,
                child: const Icon(Icons.soup_kitchen),
              ),
              text: 'Kitchen KDS',
            ),
            const Tab(icon: Icon(Icons.list_alt), text: 'Orders'),
            const Tab(icon: Icon(Icons.inventory_2), text: 'Stock'),
            const Tab(icon: Icon(Icons.account_balance_wallet), text: 'Payouts'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildKdsTab(context, orderProvider, auth),
          _buildAllOrdersTab(context, orderProvider, auth),
          _buildInventoryTab(context),
          _buildPayoutsTab(context, orderProvider),
        ],
      ),
    );
  }

  Widget _buildPasscodeLoginGate(BuildContext context, AuthProvider auth) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryEmerald.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.storefront, size: 48, color: AppTheme.primaryEmerald),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Seller Portal Access',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  'Enter Merchant Terminal Passcode (e.g. 123 or 364710)',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _passcodeController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Seller Terminal Passcode',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                ),
                if (auth.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    auth.errorMessage!,
                    style: const TextStyle(color: AppTheme.accentCrimson, fontSize: 13),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: auth.isLoading
                        ? null
                        : () async {
                            final ok = await auth.loginSellerPasscode(_passcodeController.text);
                            if (ok && mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Logged into Seller Portal!')),
                              );
                            }
                          },
                    child: auth.isLoading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Access Seller Portal'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKdsTab(BuildContext context, OrderProvider orderProvider, AuthProvider auth) {
    final kdsList = orderProvider.kdsOrders;

    if (kdsList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline, size: 64, color: Colors.green.shade400),
            const SizedBox(height: 12),
            const Text(
              'Kitchen is All Clear!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'No pending orders right now',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: kdsList.length,
      itemBuilder: (ctx, index) {
        final order = kdsList[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 14),
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: order.status == 'PENDING'
                  ? AppTheme.accentGold
                  : (order.status == 'PREPARING' ? AppTheme.primaryEmerald : Colors.grey.shade300),
              width: 2,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryEmerald,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'ORDER #${order.id}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          order.createdAt,
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                    Chip(
                      label: Text(
                        order.status,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.white),
                      ),
                      backgroundColor: order.status == 'PENDING'
                          ? Colors.orange.shade800
                          : (order.status == 'PREPARING' ? Colors.purple.shade700 : Colors.green.shade700),
                    ),
                  ],
                ),
                const Divider(height: 20),
                Text(
                  'Customer: ${order.customerName ?? "Customer"} (${order.customerPhone ?? "N/A"})',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 8),
                const Text('Items to Prepare:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 4),
                ...order.items.map((it) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppTheme.accentGold.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Text('${it.quantity}x', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(it.productName, style: const TextStyle(fontWeight: FontWeight.w500))),
                          Text('₹${(it.price * it.quantity).toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    )),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (order.status == 'PENDING') ...[
                      OutlinedButton(
                        onPressed: () => orderProvider.updateOrderStatus(orderId: order.id, newStatus: 'CANCELLED', token: auth.token),
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                        child: const Text('Reject'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () => orderProvider.updateOrderStatus(orderId: order.id, newStatus: 'PREPARING', token: auth.token),
                        icon: const Icon(Icons.soup_kitchen, size: 16),
                        label: const Text('Start Preparing'),
                      ),
                    ] else if (order.status == 'PREPARING') ...[
                      ElevatedButton.icon(
                        onPressed: () => orderProvider.updateOrderStatus(orderId: order.id, newStatus: 'READY_FOR_PICKUP', token: auth.token),
                        icon: const Icon(Icons.check_circle, size: 16),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700),
                        label: const Text('Mark Ready for Pickup'),
                      ),
                    ] else if (order.status == 'READY_FOR_PICKUP') ...[
                      Chip(
                        avatar: const Icon(Icons.moped, size: 16, color: Colors.white),
                        label: const Text('Waiting Driver Pickup', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        backgroundColor: Colors.blue.shade700,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAllOrdersTab(BuildContext context, OrderProvider orderProvider, AuthProvider auth) {
    final list = orderProvider.orders;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (ctx, idx) {
        final o = list[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text('Order #${o.id} - ${o.customerName ?? "Customer"}', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${o.items.length} items • ₹${o.totalAmount.toStringAsFixed(0)} • ${o.paymentMethod} (${o.paymentStatus})'),
            trailing: Chip(
              label: Text(o.status, style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
              backgroundColor: o.status == 'DELIVERED' ? Colors.green.shade700 : AppTheme.primaryEmerald,
            ),
          ),
        );
      },
    );
  }

  Widget _buildInventoryTab(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: productProvider.allProducts.length,
      itemBuilder: (ctx, idx) {
        final p = productProvider.allProducts[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: SwitchListTile(
            title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${p.categoryName ?? "Category"} • ₹${p.price.toStringAsFixed(0)}'),
            secondary: CircleAvatar(
              backgroundColor: p.isAvailable ? AppTheme.primaryEmerald.withOpacity(0.15) : Colors.grey.shade300,
              child: Icon(Icons.eco, color: p.isAvailable ? AppTheme.primaryEmerald : Colors.grey),
            ),
            value: p.isAvailable,
            activeColor: AppTheme.primaryEmerald,
            onChanged: (val) {
              productProvider.toggleStockLocally(p.id);
            },
          ),
        );
      },
    );
  }

  Widget _buildPayoutsTab(BuildContext context, OrderProvider orderProvider) {
    final completed = orderProvider.orders.where((o) => o.status == 'DELIVERED').toList();
    final totalRev = completed.fold<double>(0.0, (sum, o) => sum + o.totalAmount);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primaryEmerald, AppTheme.primaryLight],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Text('Daily Revenue Earnings', style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 6),
                Text('₹${totalRev.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildMetricStat('Completed', '${completed.length} Orders'),
                    _buildMetricStat('Active KDS', '${orderProvider.kdsOrders.length} Orders'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricStat(String title, String val) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 2),
        Text(val, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
      ],
    );
  }
}
