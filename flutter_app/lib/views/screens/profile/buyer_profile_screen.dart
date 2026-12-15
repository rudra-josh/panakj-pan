import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../config/theme.dart';
import '../../../models/order.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/order_provider.dart';

import 'address_management_sheet.dart';
import 'coupons_offers_screen.dart';
import 'edit_profile_dialog.dart';
import 'help_support_screen.dart';
import 'payment_methods_screen.dart';
import 'policy_terms_dialog.dart';
import 'reward_points_screen.dart';
import 'wishlist_screen.dart';

class BuyerProfileScreen extends StatefulWidget {
  final Function(int)? onNavigateToTab;

  const BuyerProfileScreen({super.key, this.onNavigateToTab});

  @override
  State<BuyerProfileScreen> createState() => _BuyerProfileScreenState();
}

class _BuyerProfileScreenState extends State<BuyerProfileScreen> {
  String _selectedOrderFilter = 'All';

  // Notification Preferences State
  bool _pushNotifications = true;
  bool _whatsappUpdates = true;
  bool _promoOffers = true;
  bool _smsAlerts = false;

  void _showEditProfile() async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const EditProfileDialog(),
    );

    if (result == true) {
      setState(() {});
    }
  }

  void _confirmLogout(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.logout, color: AppTheme.offerDiscountRed),
              SizedBox(width: 10),
              Text('Log Out'),
            ],
          ),
          content: const Text(
            'Are you sure you want to log out of your Pankaj Paan account?',
            style: TextStyle(fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                auth.logout();
                if (widget.onNavigateToTab != null) {
                  widget.onNavigateToTab!(0);
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Logged out successfully'),
                    backgroundColor: AppTheme.primaryDarkGreen,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.offerDiscountRed,
              ),
              child: const Text('Yes, Log Out'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);
    final user = auth.user;

    final myOrders = orderProvider.myOrders;
    final currentOrders = myOrders.where((o) => o.status != 'DELIVERED' && o.status != 'CANCELLED').toList();
    final completedOrders = myOrders.where((o) => o.status == 'DELIVERED').toList();
    final cancelledOrders = myOrders.where((o) => o.status == 'CANCELLED').toList();

    List<OrderModel> filteredOrders;
    if (_selectedOrderFilter == 'Current') {
      filteredOrders = currentOrders;
    } else if (_selectedOrderFilter == 'Completed') {
      filteredOrders = completedOrders;
    } else if (_selectedOrderFilter == 'Cancelled') {
      filteredOrders = cancelledOrders;
    } else {
      filteredOrders = myOrders;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Buyer Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_note, color: Colors.white),
            tooltip: 'Edit Profile',
            onPressed: _showEditProfile,
          ),
          IconButton(
            icon: const Icon(Icons.support_agent, color: Colors.white),
            tooltip: 'Help & Support',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HelpSupportScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Profile Photo & Info Header Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0B4D2C), Color(0xFF146B3A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryPaanGreen.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          // Profile Photo / Avatar Badge
                          Stack(
                            children: [
                              CircleAvatar(
                                radius: 36,
                                backgroundColor: AppTheme.premiumGold,
                                child: CircleAvatar(
                                  radius: 33,
                                  backgroundImage: getProfileImageProvider(user?.photoUrl),
                                  child: getProfileImageProvider(user?.photoUrl) == null
                                      ? Text(
                                          user?.name.isNotEmpty == true ? user!.name.substring(0, 1).toUpperCase() : 'P',
                                          style: const TextStyle(
                                            fontSize: 28,
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.premiumGold,
                                          ),
                                        )
                                      : null,

                                ),
                              ),

                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: InkWell(
                                  onTap: _showEditProfile,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: AppTheme.premiumGold,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white, width: 1.5),
                                    ),
                                    child: const Icon(Icons.camera_alt, size: 12, color: Colors.black),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 16),

                          // Buyer Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.name ?? 'Valued Paan Customer',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    const Icon(Icons.phone, color: AppTheme.premiumGold, size: 12),
                                    const SizedBox(width: 4),
                                    Text(
                                      user?.phone ?? '+91 98250 12345',
                                      style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 12),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    const Icon(Icons.email, color: AppTheme.premiumGold, size: 12),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        user?.email ?? 'buyer@paanparlour.com',
                                        style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(color: Colors.white24, height: 1),
                      const SizedBox(height: 12),

                      // Member Status & Quick Location Bar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.premiumGold.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.premiumGold.withOpacity(0.8)),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.workspace_premium, color: AppTheme.premiumGold, size: 14),
                                SizedBox(width: 4),
                                Text(
                                  'GOLD MUKHWAS MEMBER',
                                  style: TextStyle(
                                    color: AppTheme.premiumGold,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: _showEditProfile,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.edit, color: Colors.white, size: 12),
                                  SizedBox(width: 4),
                                  Text(
                                    'Edit Profile',
                                    style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 2. Metrics Quick Bar Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        icon: Icons.receipt_long,
                        count: '${myOrders.length}',
                        label: 'My Orders',
                        color: AppTheme.primaryPaanGreen,
                        onTap: () {
                          if (widget.onNavigateToTab != null) {
                            widget.onNavigateToTab!(2);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildMetricCard(
                        icon: Icons.stars,
                        count: '350',
                        label: 'Paan Coins',
                        color: AppTheme.premiumGold,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const RewardPointsScreen()),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildMetricCard(
                        icon: Icons.location_on,
                        count: '3',
                        label: 'Addresses',
                        color: AppTheme.secondaryGreen,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const AddressManagementSheet()),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildMetricCard(
                        icon: Icons.local_offer,
                        count: '4',
                        label: 'Coupons',
                        color: AppTheme.offerDiscountRed,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CouponsOffersScreen()),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 3. My Orders Section
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(color: AppTheme.cardBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.shopping_bag_outlined, color: AppTheme.primaryPaanGreen),
                                SizedBox(width: 8),
                                Text(
                                  'My Orders',
                                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppTheme.mainText),
                                ),
                              ],
                            ),
                            TextButton.icon(
                              onPressed: () {
                                if (widget.onNavigateToTab != null) {
                                  widget.onNavigateToTab!(2);
                                }
                              },
                              icon: const Icon(Icons.history, size: 16),
                              label: const Text('View All History'),
                              style: TextButton.styleFrom(foregroundColor: AppTheme.primaryPaanGreen),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Filter Chips (All, Current, Completed, Cancelled)
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: ['All', 'Current', 'Completed', 'Cancelled'].map((filter) {
                              final isSelected = _selectedOrderFilter == filter;
                              int badgeCount = 0;
                              if (filter == 'Current') badgeCount = currentOrders.length;
                              if (filter == 'Completed') badgeCount = completedOrders.length;
                              if (filter == 'Cancelled') badgeCount = cancelledOrders.length;
                              if (filter == 'All') badgeCount = myOrders.length;

                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  showCheckmark: false,
                                  selected: isSelected,
                                  selectedColor: AppTheme.primaryPaanGreen,
                                  backgroundColor: Colors.grey.shade100,
                                  labelStyle: TextStyle(
                                    color: isSelected ? Colors.white : AppTheme.mainText,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    fontSize: 12,
                                  ),
                                  label: Text('$filter ($badgeCount)'),
                                  onSelected: (_) {
                                    setState(() {
                                      _selectedOrderFilter = filter;
                                    });
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Filtered Order List
                        if (filteredOrders.isEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            alignment: Alignment.center,
                            child: const Text(
                              'No orders found for selected filter.',
                              style: TextStyle(color: AppTheme.secondaryText, fontSize: 13),
                            ),
                          )
                        else
                          ...filteredOrders.take(2).map((order) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppTheme.cardBorder),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: AppTheme.primaryPaanGreen.withOpacity(0.12),
                                    child: const Icon(Icons.local_florist, color: AppTheme.primaryPaanGreen, size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Order #${order.id}',
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: _getOrderStatusColor(order.status).withOpacity(0.15),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                order.status.replaceAll('_', ' '),
                                                style: TextStyle(
                                                  color: _getOrderStatusColor(order.status),
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${order.items.length} items • ₹${order.totalAmount.toStringAsFixed(0)}',
                                          style: const TextStyle(fontSize: 12, color: AppTheme.secondaryText),
                                        ),
                                        Text(
                                          order.createdAt,
                                          style: const TextStyle(fontSize: 10, color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right, color: Colors.grey),
                                ],
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 4. Delivery Address Management Tile
                _buildOptionTile(
                  icon: Icons.location_on_outlined,
                  iconColor: AppTheme.primaryPaanGreen,
                  title: 'Delivery Address Management',
                  subtitle: 'Default: ${orderProvider.selectedLocation}',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddressManagementSheet()),
                    );
                  },
                ),

                // 5. Wishlist / Favorites Tile
                _buildOptionTile(
                  icon: Icons.favorite_border,
                  iconColor: AppTheme.offerDiscountRed,
                  title: 'Favorites / Wishlist',
                  subtitle: 'Quick re-order your favorite Paan & Mukhwas items',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const WishlistScreen()),
                    );
                  },
                ),

                // 6. Coupons & Offers Tile
                _buildOptionTile(
                  icon: Icons.local_offer_outlined,
                  iconColor: AppTheme.premiumGold,
                  title: 'Coupons and Offers',
                  subtitle: '4 Active discount codes available in Botad',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CouponsOffersScreen()),
                    );
                  },
                ),

                // 7. Reward Points Tile
                _buildOptionTile(
                  icon: Icons.stars_outlined,
                  iconColor: AppTheme.secondaryGreen,
                  title: 'Reward Points (Paan Cash)',
                  subtitle: '350 Coins Balance (≈ ₹35 Savings)',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RewardPointsScreen()),
                    );
                  },
                ),

                // 8. Payment Methods Tile
                _buildOptionTile(
                  icon: Icons.payment_outlined,
                  iconColor: AppTheme.primaryPaanGreen,
                  title: 'Payment Methods & History',
                  subtitle: 'Manage saved UPI IDs & past payment logs',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PaymentMethodsScreen()),
                    );
                  },
                ),

                // 9. Notifications Settings Section
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: AppTheme.cardBorder),
                  ),
                  child: ExpansionTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryPaanGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.notifications_active_outlined, color: AppTheme.primaryPaanGreen),
                    ),
                    title: const Text(
                      'Notifications Settings',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.mainText),
                    ),
                    subtitle: const Text('Order updates, WhatsApp alerts, & promos', style: TextStyle(fontSize: 12, color: AppTheme.secondaryText)),
                    children: [
                      SwitchListTile(
                        value: _pushNotifications,
                        title: const Text('Push Notifications', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        subtitle: const Text('Real-time order status changes', style: TextStyle(fontSize: 11)),
                        activeColor: AppTheme.primaryPaanGreen,
                        onChanged: (val) => setState(() => _pushNotifications = val),
                      ),
                      SwitchListTile(
                        value: _whatsappUpdates,
                        title: const Text('WhatsApp Tracking Updates', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        subtitle: const Text('Delivery rider assignment alerts', style: TextStyle(fontSize: 11)),
                        activeColor: const Color(0xFF25D366),
                        onChanged: (val) => setState(() => _whatsappUpdates = val),
                      ),
                      SwitchListTile(
                        value: _promoOffers,
                        title: const Text('Promotions & Discounts', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        subtitle: const Text('Weekend cashback & new product drops', style: TextStyle(fontSize: 11)),
                        activeColor: AppTheme.primaryPaanGreen,
                        onChanged: (val) => setState(() => _promoOffers = val),
                      ),
                      SwitchListTile(
                        value: _smsAlerts,
                        title: const Text('SMS Alerts', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        subtitle: const Text('SMS delivery confirmation', style: TextStyle(fontSize: 11)),
                        activeColor: AppTheme.primaryPaanGreen,
                        onChanged: (val) => setState(() => _smsAlerts = val),
                      ),
                    ],
                  ),
                ),

                // 10. Help & Support Tile
                _buildOptionTile(
                  icon: Icons.headset_mic_outlined,
                  iconColor: AppTheme.primaryDarkGreen,
                  title: 'Help & Support',
                  subtitle: 'Call parlour manager, WhatsApp chat, & FAQs',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const HelpSupportScreen()),
                    );
                  },
                ),

                // 11. Privacy Policy & Terms Tile
                _buildOptionTile(
                  icon: Icons.gavel_outlined,
                  iconColor: AppTheme.secondaryText,
                  title: 'Privacy Policy & Terms of Conditions',
                  subtitle: 'App policies, age restrictions (18+), & data security',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PolicyTermsDialog()),
                    );
                  },
                ),

                const SizedBox(height: 20),

                // 12. Logout Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmLogout(context, auth),
                    icon: const Icon(Icons.logout, color: AppTheme.offerDiscountRed),
                    label: const Text(
                      'Log Out of Account',
                      style: TextStyle(
                        color: AppTheme.offerDiscountRed,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTheme.offerDiscountRed, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required String count,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              count,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppTheme.mainText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.cardBorder),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.mainText),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: AppTheme.secondaryText),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }

  Color _getOrderStatusColor(String status) {
    switch (status) {
      case 'DELIVERED':
        return AppTheme.successGreen;
      case 'CANCELLED':
        return AppTheme.offerDiscountRed;
      case 'PREPARING':
        return AppTheme.statusPreparing;
      case 'OUT_FOR_DELIVERY':
        return AppTheme.primaryPaanGreen;
      default:
        return AppTheme.statusPending;
    }
  }
}
