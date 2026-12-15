import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../config/theme.dart';
import '../../../models/order.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/order_provider.dart';
import '../../../providers/product_provider.dart';
import '../../widgets/order_status_timeline.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      final productProvider =
          Provider.of<ProductProvider>(context, listen: false);
      if (auth.isAdmin) {
        orderProvider.fetchAdminOrders(auth.token);
        productProvider.fetchProductsAndCategories();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);
    final productProvider = Provider.of<ProductProvider>(context);
    final currencyFormatter =
        NumberFormat.currency(symbol: '₹', decimalDigits: 0);

    if (!auth.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Admin Dashboard')),
        body: const Center(
          child: Text('Access Denied. Admin privilege required.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Portal'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.receipt_long), text: 'Orders Management'),
            Tab(icon: Icon(Icons.inventory_2), text: 'Product Availability'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              orderProvider.fetchAdminOrders(auth.token);
              productProvider.fetchProductsAndCategories();
            },
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Orders Management
          orderProvider.isLoading
              ? const Center(
                  child:
                      CircularProgressIndicator(color: AppTheme.primaryEmerald))
              : orderProvider.adminOrders.isEmpty
                  ? const Center(child: Text('No orders recorded yet'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: orderProvider.adminOrders.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final order = orderProvider.adminOrders[index];
                        return _buildAdminOrderCard(context, order,
                            orderProvider, auth, currencyFormatter);
                      },
                    ),

          // Tab 2: Product Stock & Availability Toggle
          productProvider.isLoading
              ? const Center(
                  child:
                      CircularProgressIndicator(color: AppTheme.primaryEmerald))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: productProvider.allProducts.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final product = productProvider.allProducts[index];
                    return Card(
                      child: ListTile(
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryEmerald.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.fastfood,
                              color: AppTheme.primaryEmerald),
                        ),
                        title: Text(product.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          '${currencyFormatter.format(product.price)} • ${product.categoryName ?? "General"}',
                        ),
                        trailing: Switch(
                          value: product.isAvailable,
                          activeColor: AppTheme.primaryEmerald,
                          onChanged: (val) {
                            productProvider.toggleAvailability(
                                product.id, product.isAvailable, auth.token);
                          },
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildAdminOrderCard(
      BuildContext context,
      OrderModel order,
      OrderProvider orderProvider,
      AuthProvider auth,
      NumberFormat currencyFormatter) {
    final statusColor = OrderStatusTimeline.getStatusColor(order.status);
    final statuses = [
      'PENDING',
      'ACCEPTED',
      'PREPARING',
      'OUT_FOR_DELIVERY',
      'DELIVERED',
      'CANCELLED'
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Order #${order.id}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    order.status,
                    style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            Text(
                'Customer: ${order.customerName ?? "User #${order.userId}"} (${order.customerPhone ?? ""})'),
            if (order.addressLine != null)
              Text(
                  'Address: ${order.addressLine}, ${order.city} - ${order.pincode}'),
            const SizedBox(height: 12),

            // Dropdown Status Change
            Row(
              children: [
                const Text('Update Status: ',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: order.status,
                  onChanged: (newStatus) {
                    if (newStatus != null && newStatus != order.status) {
                      orderProvider.updateOrderStatus(
                        orderId: order.id,
                        newStatus: newStatus,
                        token: auth.token,
                      );
                    }
                  },
                  items: statuses.map((st) {
                    return DropdownMenuItem<String>(
                      value: st,
                      child: Text(
                        st.replaceAll('_', ' '),
                        style: TextStyle(
                          color: OrderStatusTimeline.getStatusColor(st),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
            const Divider(),

            const Text('Order Items:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            ...order.items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${item.quantity}x ${item.productName}'),
                      Text(
                          currencyFormatter.format(item.price * item.quantity)),
                    ],
                  ),
                )),
            const SizedBox(height: 8),
            Text(
              'Total: ${currencyFormatter.format(order.totalAmount)}',
              style: const TextStyle(
                  fontWeight: FontWeight.w800, color: AppTheme.primaryEmerald),
            ),
          ],
        ),
      ),
    );
  }
}
