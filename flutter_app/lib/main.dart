import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/order_provider.dart';
import 'providers/product_provider.dart';
import 'views/screens/admin/admin_dashboard_screen.dart';
import 'views/screens/auth/login_screen.dart';
import 'views/screens/cart/cart_screen.dart';
import 'views/screens/home/home_screen.dart';
import 'views/screens/orders/order_history_screen.dart';
import 'views/widgets/responsive_navigation.dart';

import 'views/screens/delivery/delivery_dashboard_screen.dart';
import 'views/screens/profile/buyer_profile_screen.dart';
import 'views/screens/seller/seller_dashboard_screen.dart';

import 'services/firebase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService.instance.initialize();
  runApp(const PaanParlourApp());
}


class PaanParlourApp extends StatelessWidget {
  const PaanParlourApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
      ],
      child: MaterialApp(
        title: 'Pankaj Paan',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.lightTheme,
        themeMode: ThemeMode.light,
        scrollBehavior: const MaterialScrollBehavior().copyWith(
          dragDevices: {
            PointerDeviceKind.touch,
            PointerDeviceKind.mouse,
            PointerDeviceKind.trackpad,
            PointerDeviceKind.stylus,
          },
        ),
        home: const MainShellScreen(),
      ),
    );
  }
}

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  void _onTabChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    Widget activeBody;

    if (auth.portalMode == 'seller') {
      activeBody = const SellerDashboardScreen();
    } else if (auth.portalMode == 'delivery') {
      activeBody = const DeliveryDashboardScreen();
    } else if (auth.portalMode == 'admin') {
      activeBody = const AdminDashboardScreen();
    } else {
      final List<Widget> customerScreens = [
        HomeScreen(onNavigateToTab: _onTabChanged),
        const CartScreen(),
        const OrderHistoryScreen(),
        _buildAccountOrLoginScreen(auth),
      ];
      final safeIndex = _currentIndex < customerScreens.length ? _currentIndex : 0;
      activeBody = IndexedStack(
        index: safeIndex,
        children: customerScreens,
      );
    }

    return ResponsiveNavigation(
      currentIndex: _currentIndex,
      onIndexChanged: _onTabChanged,
      body: activeBody,
    );
  }


  Widget _buildAccountOrLoginScreen(AuthProvider auth) {
    if (!auth.isAuthenticated) {
      return LoginScreen(
        onLoginSuccess: () {
          setState(() {
            _currentIndex = 0;
          });
        },
      );
    }

    return BuyerProfileScreen(onNavigateToTab: _onTabChanged);
  }
}

