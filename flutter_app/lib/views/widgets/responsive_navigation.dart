import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../utils/responsive.dart';
import '../screens/profile/edit_profile_dialog.dart';

class ResponsiveNavigation extends StatelessWidget {

  final int currentIndex;
  final ValueChanged<int> onIndexChanged;
  final Widget body;

  const ResponsiveNavigation({
    super.key,
    required this.currentIndex,
    required this.onIndexChanged,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final cart = Provider.of<CartProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);
    final isDesktop = Responsive.isDesktop(context);
    final isTablet = Responsive.isTablet(context);

    List<NavigationDestination> navDestinationList;

    if (auth.portalMode == 'seller') {
      navDestinationList = const [
        NavigationDestination(icon: Icon(Icons.soup_kitchen_outlined), selectedIcon: Icon(Icons.soup_kitchen, color: AppTheme.primaryEmerald), label: 'Live KDS'),
        NavigationDestination(icon: Icon(Icons.list_alt_outlined), selectedIcon: Icon(Icons.list_alt, color: AppTheme.primaryEmerald), label: 'Orders'),
        NavigationDestination(icon: Icon(Icons.inventory_2_outlined), selectedIcon: Icon(Icons.inventory_2, color: AppTheme.primaryEmerald), label: 'Inventory'),
        NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), selectedIcon: Icon(Icons.account_balance_wallet, color: AppTheme.primaryEmerald), label: 'Payouts'),
      ];
    } else if (auth.portalMode == 'delivery') {
      navDestinationList = const [
        NavigationDestination(icon: Icon(Icons.moped_outlined), selectedIcon: Icon(Icons.moped, color: AppTheme.primaryEmerald), label: 'Pickups'),
        NavigationDestination(icon: Icon(Icons.navigation_outlined), selectedIcon: Icon(Icons.navigation, color: AppTheme.primaryEmerald), label: 'Active Route'),
        NavigationDestination(icon: Icon(Icons.payments_outlined), selectedIcon: Icon(Icons.payments, color: AppTheme.primaryEmerald), label: 'Earnings'),
      ];
    } else if (auth.portalMode == 'admin') {
      navDestinationList = const [
        NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard, color: AppTheme.primaryEmerald), label: 'Metrics'),
        NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront, color: AppTheme.primaryEmerald), label: 'Catalog'),
        NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long, color: AppTheme.primaryEmerald), label: 'Orders'),
      ];
    } else {
      navDestinationList = [
        const NavigationDestination(
          icon: Icon(Icons.storefront_outlined),
          selectedIcon: Icon(Icons.storefront, color: AppTheme.primaryEmerald),
          label: 'Shop',
        ),
        NavigationDestination(
          icon: Badge(
            label: Text('${cart.totalItemCount}'),
            isLabelVisible: cart.totalItemCount > 0,
            child: const Icon(Icons.shopping_cart_outlined),
          ),
          selectedIcon: Badge(
            label: Text('${cart.totalItemCount}'),
            isLabelVisible: cart.totalItemCount > 0,
            child: const Icon(Icons.shopping_cart, color: AppTheme.primaryEmerald),
          ),
          label: 'Cart',
        ),
        const NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long, color: AppTheme.primaryEmerald),
          label: 'Orders',
        ),
        NavigationDestination(
          icon: Icon(auth.isAuthenticated ? Icons.person_outlined : Icons.login_outlined),
          selectedIcon: Icon(auth.isAuthenticated ? Icons.person : Icons.login, color: AppTheme.primaryEmerald),
          label: auth.isAuthenticated ? 'Account' : 'Login',
        ),
      ];
    }

    final safeIndex = currentIndex < navDestinationList.length ? currentIndex : 0;

    return Scaffold(
      body: (isDesktop || isTablet)
          ? Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF0C3B1E),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: _buildHeaderContent(context, auth, orderProvider),
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      NavigationRail(
                        extended: isDesktop,
                        minExtendedWidth: 200,
                        backgroundColor: Theme.of(context).cardTheme.color,
                        selectedIndex: safeIndex,
                        onDestinationSelected: onIndexChanged,
                        labelType: isDesktop ? NavigationRailLabelType.none : NavigationRailLabelType.selected,
                        destinations: navDestinationList.map((d) {
                          return NavigationRailDestination(
                            icon: d.icon,
                            selectedIcon: d.selectedIcon,
                            label: Text(d.label),
                          );
                        }).toList(),
                      ),
                      const VerticalDivider(thickness: 1, width: 1),
                      Expanded(child: body),
                    ],
                  ),
                ),
              ],
            )
          : NestedScrollView(
              floatHeaderSlivers: true,
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  SliverAppBar(
                    floating: true,
                    snap: true,
                    pinned: false,
                    automaticallyImplyLeading: false,

                    backgroundColor: const Color(0xFF0C3B1E),
                    elevation: innerBoxIsScrolled ? 4 : 0,
                    toolbarHeight: 60,
                    titleSpacing: 0,
                    title: SafeArea(
                      child: _buildHeaderContent(context, auth, orderProvider),
                    ),
                  ),

                ];
              },
              body: body,
            ),
      bottomNavigationBar: (!isDesktop && !isTablet)
          ? NavigationBar(
              selectedIndex: safeIndex,
              onDestinationSelected: onIndexChanged,
              destinations: navDestinationList,
              indicatorColor: AppTheme.primaryEmerald.withValues(alpha: 0.15),
            )
          : null,
    );
  }

  Widget _buildHeaderContent(BuildContext context, AuthProvider auth, OrderProvider orderProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          // Paan Parlour Brand Icon Badge
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFFF7C948).withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFF7C948).withValues(alpha: 0.6), width: 1),
            ),
            child: const Icon(Icons.local_florist, color: Color(0xFFF7C948), size: 18),
          ),
          const SizedBox(width: 8),

          // Location Address Dropdown (Compulsory Location Selector)
          Expanded(
            child: InkWell(
              onTap: () => _showLocationSelectorDialog(context, orderProvider),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Text(
                          'Delivering to Home',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                        Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 18),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Color(0xFFF7C948), size: 11),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            orderProvider.selectedLocation,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),

          // Store Status Indicator (Clickable ONLY in Seller Portal)
          InkWell(
            onTap: (auth.portalMode == 'seller' || auth.isAdmin)
                ? () => orderProvider.toggleShopStatus()
                : null,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: orderProvider.isShopOpen ? const Color(0xFF1B5E20) : const Color(0xFFB71C1C),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: orderProvider.isShopOpen ? Colors.greenAccent : Colors.redAccent, width: 0.8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 6, color: orderProvider.isShopOpen ? Colors.greenAccent : Colors.white),
                  const SizedBox(width: 3),
                  Text(
                    orderProvider.isShopOpen ? 'OPEN' : 'CLOSED',
                    style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),

          // User Profile Avatar & Portal Switcher
          PopupMenuButton<String>(
            onSelected: (val) {
              if (val == 'profile') {
                onIndexChanged(3); // Navigate directly to Buyer Profile Screen
              } else if (auth.canAccessPortal(val)) {
                auth.setPortalMode(val);
                onIndexChanged(0);
              }
            },
            tooltip: 'Buyer Profile & Account',
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: (auth.canAccessPortal('seller') || auth.canAccessPortal('delivery') || auth.canAccessPortal('admin'))
                ? Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFF7C948).withValues(alpha: 0.7)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: const Color(0xFFF7C948),
                          child: Text(
                            auth.user?.name.isNotEmpty == true ? auth.user!.name.substring(0, 1).toUpperCase() : 'U',
                            style: const TextStyle(color: Color(0xFF0C3B1E), fontSize: 11, fontWeight: FontWeight.w900),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          auth.portalMode == 'seller'
                              ? 'SELLER'
                              : auth.portalMode == 'delivery'
                                  ? 'DELIVERY'
                                  : auth.portalMode == 'admin'
                                      ? 'ADMIN'
                                      : 'BUYER',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const Icon(Icons.arrow_drop_down, color: Colors.white, size: 16),
                      ],
                    ),
                  )
                : InkWell(
                    onTap: () => onIndexChanged(3),
                    borderRadius: BorderRadius.circular(20),
                    child: CircleAvatar(
                      radius: 17,
                      backgroundColor: const Color(0xFFF7C948),
                      backgroundImage: getProfileImageProvider(auth.user?.photoUrl),
                      child: getProfileImageProvider(auth.user?.photoUrl) == null
                          ? Text(
                              auth.user?.name.isNotEmpty == true ? auth.user!.name.substring(0, 1).toUpperCase() : 'U',
                              style: const TextStyle(
                                color: Color(0xFF0C3B1E),
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            )
                          : null,
                    ),


                  ),
            itemBuilder: (ctx) {
              final menuEntries = <PopupMenuEntry<String>>[
                const PopupMenuItem(
                  value: 'profile',
                  child: Row(
                    children: [
                      Icon(Icons.person_pin, color: AppTheme.primaryEmerald, size: 20),
                      SizedBox(width: 10),
                      Text(
                        '👤 My Buyer Profile',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'customer',
                  child: Row(
                    children: [
                      const Icon(Icons.shopping_bag, color: AppTheme.primaryEmerald, size: 20),
                      const SizedBox(width: 10),
                      Text(
                        '🛒 Buyer / Customer Portal',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: auth.portalMode == 'customer' ? AppTheme.primaryEmerald : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ];

              if (auth.canAccessPortal('seller')) {
                menuEntries.add(
                  PopupMenuItem(
                    value: 'seller',
                    child: Row(
                      children: [
                        const Icon(Icons.storefront, color: Colors.amber, size: 20),
                        const SizedBox(width: 10),
                        Text(
                          '🏪 Seller / Merchant Portal',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: auth.portalMode == 'seller' ? AppTheme.primaryEmerald : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (auth.canAccessPortal('delivery')) {
                menuEntries.add(
                  PopupMenuItem(
                    value: 'delivery',
                    child: Row(
                      children: [
                        const Icon(Icons.moped, color: Colors.blue, size: 20),
                        const SizedBox(width: 10),
                        Text(
                          '🛵 Delivery Driver Portal',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: auth.portalMode == 'delivery' ? AppTheme.primaryEmerald : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (auth.canAccessPortal('admin')) {
                menuEntries.add(
                  PopupMenuItem(
                    value: 'admin',
                    child: Row(
                      children: [
                        const Icon(Icons.admin_panel_settings, color: Colors.purple, size: 20),
                        const SizedBox(width: 10),
                        Text(
                          '⚙️ Super Admin Portal',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: auth.portalMode == 'admin' ? AppTheme.primaryEmerald : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return menuEntries;
            },
          ),
        ],
      ),
    );
  }

  void _showLocationSelectorDialog(BuildContext context, OrderProvider orderProvider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.location_on, color: AppTheme.primaryEmerald, size: 22),
                      SizedBox(width: 6),
                      Text(
                        'Compulsory Delivery Location',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.mainText,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.accentCrimson.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppTheme.accentCrimson.withValues(alpha: 0.4)),
                    ),
                    child: const Text(
                      'REQUIRED',
                      style: TextStyle(
                        color: AppTheme.accentCrimson,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Delivery is strictly available only for Botad (364710). Select your compulsory location:',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 10),

              // Live Location GPS Auto-Detect Button
              InkWell(
                onTap: () {
                  orderProvider.setSelectedLocation('GPS: Station Road, Botad - 364710 (Live)');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.my_location, color: Colors.white, size: 18),
                          SizedBox(width: 8),
                          Text('Live GPS Location set: Station Road, Botad - 364710'),
                        ],
                      ),
                      backgroundColor: AppTheme.primaryEmerald,
                      duration: Duration(seconds: 2),
                    ),
                  );
                  Navigator.of(ctx).pop();
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0C3B1E),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0C3B1E).withValues(alpha: 0.25),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.my_location, color: Color(0xFFF7C948), size: 20),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Use Current Live Location',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              'GPS Auto-Detect • Botad, Gujarat (364710)',
                              style: TextStyle(
                                color: Color(0xFFF7C948),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7C948),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'GPS ON',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              ...[
                'Station Road, Botad - 364710',
                'Paliyad Road, Botad - 364710',
                'Salangpur Road, Botad - 364710',
                'Clock Tower Chowk, Botad - 364710',
                'Bhavnagar Road, Botad - 364710',
                'Lati Bazaar, Botad - 364710',
                'Turkha Road, Botad - 364710',
              ].map((loc) {
                final isSelected = orderProvider.selectedLocation == loc;
                return InkWell(
                  onTap: () {
                    orderProvider.setSelectedLocation(loc);
                    Navigator.of(ctx).pop();
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    margin: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.primaryEmerald.withValues(alpha: 0.1) : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? AppTheme.primaryEmerald : Colors.grey.shade300,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                          color: isSelected ? AppTheme.primaryEmerald : Colors.grey,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            loc,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? AppTheme.primaryEmerald : Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
