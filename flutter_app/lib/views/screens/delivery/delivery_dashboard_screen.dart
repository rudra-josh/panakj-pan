import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../config/theme.dart';
import '../../../models/order.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/order_provider.dart';

class DeliveryDashboardScreen extends StatefulWidget {
  const DeliveryDashboardScreen({super.key});

  @override
  State<DeliveryDashboardScreen> createState() => _DeliveryDashboardScreenState();
}

class _DeliveryDashboardScreenState extends State<DeliveryDashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _passcodeController = TextEditingController();
  final _upiRefController = TextEditingController();
  bool _isOnline = true;
  OrderModel? _activeDelivery;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _passcodeController.dispose();
    _upiRefController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);

    // Passcode Login Gate if not authenticated
    if (!auth.isAuthenticated || (auth.user?.role != 'delivery' && auth.user?.role != 'admin')) {
      return _buildPasscodeLoginGate(context, auth);
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(auth.user?.name ?? 'Delivery Partner', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Text(
              'Express Paan Delivery Driver',
              style: TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(
              children: [
                Text(
                  _isOnline ? 'ON DUTY' : 'OFF DUTY',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: _isOnline ? Colors.greenAccent : Colors.white60,
                  ),
                ),
                Switch(
                  value: _isOnline,
                  activeColor: Colors.greenAccent,
                  onChanged: (val) => setState(() => _isOnline = val),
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
                label: Text('${orderProvider.availablePickupOrders.length}'),
                isLabelVisible: orderProvider.availablePickupOrders.isNotEmpty,
                child: const Icon(Icons.moped),
              ),
              text: 'Available',
            ),
            const Tab(icon: Icon(Icons.navigation), text: 'Active Route'),
            const Tab(icon: Icon(Icons.payments), text: 'Earnings'),
          ],
        ),
      ),
      body: !_isOnline
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.power_settings_new, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  const Text('You are Off Duty', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Toggle On Duty switch above to start receiving delivery requests', style: TextStyle(color: Colors.grey.shade600)),
                ],
              ),
            )
          : TabBarView(
              controller: _tabController,
              children: [
                _buildAvailableTab(context, orderProvider, auth),
                _buildActiveRouteTab(context, orderProvider, auth),
                _buildEarningsTab(context, orderProvider),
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
                  child: const Icon(Icons.moped, size: 48, color: AppTheme.primaryEmerald),
                ),
                const SizedBox(height: 16),
                const Text('Delivery Partner Access', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('Enter Rider Passcode (e.g. 123 for Raju, 456 for Vikram)', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                const SizedBox(height: 20),
                TextField(
                  controller: _passcodeController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Rider Passcode',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                ),
                if (auth.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(auth.errorMessage!, style: const TextStyle(color: AppTheme.accentCrimson, fontSize: 13)),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: auth.isLoading
                        ? null
                        : () async {
                            final ok = await auth.loginDeliveryPasscode(_passcodeController.text);
                            if (ok && mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Logged in as Delivery Partner!')),
                              );
                            }
                          },
                    child: auth.isLoading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Access Delivery Portal'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvailableTab(BuildContext context, OrderProvider orderProvider, AuthProvider auth) {
    final list = orderProvider.availablePickupOrders;

    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.directions_bike, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            const Text('No Delivery Requests Nearby', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('New orders ready for pickup will show up here automatically', style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (ctx, idx) {
        final order = list[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Order #${order.id}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.green.shade800, borderRadius: BorderRadius.circular(12)),
                      child: const Text('Earn ₹40 payout', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.store, size: 16, color: AppTheme.primaryEmerald),
                    const SizedBox(width: 6),
                    const Text('Pickup: Pankaj Paan (Station Road)', style: TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.red),
                    const SizedBox(width: 6),
                    Expanded(child: Text('Dropoff: ${order.addressLine ?? "Botad City"}', style: const TextStyle(fontWeight: FontWeight.w500))),
                  ],
                ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Collect: ${order.paymentMethod} (₹${order.totalAmount.toStringAsFixed(0)})', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() => _activeDelivery = order);
                        orderProvider.updateOrderStatus(
                          orderId: order.id,
                          newStatus: 'OUT_FOR_DELIVERY',
                          token: auth.token,
                          deliveredBy: auth.user?.name ?? 'Raju Rider',
                        );
                        _tabController.animateTo(1);
                      },
                      icon: const Icon(Icons.navigation, size: 16),
                      label: const Text('Accept Delivery'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActiveRouteTab(BuildContext context, OrderProvider orderProvider, AuthProvider auth) {
    if (_activeDelivery == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.map_outlined, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            const Text('No Active Delivery Route', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Accept an order from the Available tab first', style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
      );
    }

    final order = _activeDelivery!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Simulated Interactive Map Card
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.accentGold.withOpacity(0.4)),
            ),
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.alt_route, size: 48, color: AppTheme.accentGold),
                      const SizedBox(height: 6),
                      Text('LIVE ROUTE: Station Road ➔ ${order.addressLine ?? "Botad"}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                      const Text('Estimated arrival: 8 mins (1.8 km)', style: TextStyle(color: Colors.greenAccent, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Active Order #${order.id}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Customer Name: ${order.customerName ?? "Customer"}'),
                  Text('Phone: ${order.customerPhone ?? "+91 98250 12345"}'),
                  Text('Address: ${order.addressLine ?? "Address"}'),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.phone),
                          label: const Text('Call Customer'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            _showCompleteDeliveryDialog(context, order, orderProvider, auth);
                          },
                          icon: const Icon(Icons.check_circle),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700),
                          label: const Text('Mark Delivered'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEarningsTab(BuildContext context, OrderProvider orderProvider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.blue.shade900, Colors.indigo.shade700]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                Text('Today\'s Rider Earnings', style: TextStyle(color: Colors.white70, fontSize: 14)),
                SizedBox(height: 6),
                Text('₹320', style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('8 Deliveries Completed • 100% On Time', style: TextStyle(color: Colors.greenAccent, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCompleteDeliveryDialog(BuildContext context, OrderModel order, OrderProvider orderProvider, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Complete Order #${order.id} Delivery'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Payment Method: ${order.paymentMethod}'),
            Text('Amount to collect: ₹${order.totalAmount.toStringAsFixed(0)}'),
            const SizedBox(height: 12),
            TextField(
              controller: _upiRefController,
              decoration: const InputDecoration(
                labelText: 'UPI Transaction Ref / Cash Note',
                hintText: 'e.g. UPI-DELIVERY-984321',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              orderProvider.completeDeliveryWithUpi(
                orderId: order.id,
                upiRef: _upiRefController.text.isNotEmpty ? _upiRefController.text : 'UPI-COLLECT-PASS',
                riderName: auth.user?.name ?? 'Raju Rider',
                token: auth.token,
              );
              setState(() => _activeDelivery = null);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('🎉 Order #${order.id} DELIVERED successfully!')),
              );
            },
            child: const Text('Confirm Delivered'),
          ),
        ],
      ),
    );
  }
}
