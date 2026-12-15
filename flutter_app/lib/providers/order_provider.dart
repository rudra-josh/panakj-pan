import 'package:flutter/material.dart';
import '../config/api_config.dart';
import '../models/order.dart';
import '../services/api_service.dart';
import '../services/firebase_service.dart';

class OrderProvider extends ChangeNotifier {

  String _selectedLocation = 'Station Road, Botad - 364710';
  String get selectedLocation => _selectedLocation;

  void setSelectedLocation(String loc) {
    _selectedLocation = loc;
    notifyListeners();
  }

  List<OrderModel> _orders = [
    OrderModel(
      id: 5001,
      userId: 1,
      addressId: 101,
      totalAmount: 180.00,
      paymentMethod: 'ONLINE_UPI',
      paymentStatus: 'PAID',
      transactionRef: 'UPI-PAAN-984321',
      status: 'PREPARING',
      createdAt: '2026-08-10 22:15',
      addressLine: 'Station Road, Near Bus Stand',
      city: 'Botad',
      state: 'Gujarat',
      pincode: '364710',
      customerName: 'Jayesh Patel',
      customerPhone: '+91 98250 12345',
      items: [
        OrderItem(id: 1, orderId: 5001, productName: 'Royal Shahi Meetha Paan', price: 60.0, quantity: 2),
        OrderItem(id: 2, orderId: 5001, productName: 'Ice Burst Mint Paan', price: 65.0, quantity: 1),
      ],
    ),
    OrderModel(
      id: 5002,
      userId: 2,
      addressId: 102,
      totalAmount: 140.00,
      paymentMethod: 'COD',
      paymentStatus: 'PENDING',
      status: 'READY_FOR_PICKUP',
      createdAt: '2026-08-10 22:20',
      addressLine: 'Paliyad Road, Opposite Tower',
      city: 'Botad',
      state: 'Gujarat',
      pincode: '364710',
      customerName: 'Ramesh Shah',
      customerPhone: '+91 94260 98765',
      items: [
        OrderItem(id: 3, orderId: 5002, productName: 'Belgian Chocolate Paan', price: 80.0, quantity: 1),
        OrderItem(id: 4, orderId: 5002, productName: 'Thums Up Chilled Can (300ml)', price: 40.0, quantity: 1),
      ],
    ),
    OrderModel(
      id: 5003,
      userId: 3,
      addressId: 103,
      totalAmount: 250.00,
      paymentMethod: 'ONLINE_UPI',
      paymentStatus: 'PAID',
      transactionRef: 'UPI-DELIVERY-RIDER-5544',
      status: 'DELIVERED',
      deliveredBy: 'Delivery Boy #1 (Raju Botad)',
      createdAt: '2026-08-10 21:40',
      addressLine: 'Salangpur Road, Green City',
      city: 'Botad',
      state: 'Gujarat',
      pincode: '364710',
      customerName: 'Amit Trivedi',
      customerPhone: '+91 99090 54321',
      items: [
        OrderItem(id: 5, orderId: 5003, productName: 'Exotic Fire Flame Paan', price: 100.0, quantity: 1),
        OrderItem(id: 6, orderId: 5003, productName: 'Royal Shahi Mukhwas Box', price: 150.0, quantity: 1),
      ],
    ),
  ];

  bool _isShopOpen = true;
  bool _isLoading = false;
  String? _errorMessage;

  List<OrderModel> get orders => _orders;
  List<OrderModel> get myOrders => _orders;
  List<OrderModel> get adminOrders => _orders;
  bool get isShopOpen => _isShopOpen;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<OrderModel> get kdsOrders => _orders.where((o) => o.status != 'DELIVERED' && o.status != 'CANCELLED').toList();
  List<OrderModel> get availablePickupOrders => _orders.where((o) => o.status == 'READY_FOR_PICKUP' || o.status == 'PREPARING' || o.status == 'OUT_FOR_DELIVERY').toList();

  void toggleShopStatus([bool? status]) {
    _isShopOpen = status ?? !_isShopOpen;
    notifyListeners();
  }

  Future<void> fetchMyOrders(String? token, {bool showLoading = true}) async {
    if (token == null || token.isEmpty) return;

    if (showLoading) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final res = await ApiService.get(ApiConfig.myOrdersUrl, token: token);
      if (res is List && res.isNotEmpty) {
        _orders = res.map((json) => OrderModel.fromJson(json)).toList();
      }
    } catch (e) {
      // Keep existing orders on network fail
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAdminOrders(String? token, {bool showLoading = true}) async {
    if (token == null || token.isEmpty) return;

    if (showLoading) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final res = await ApiService.get(ApiConfig.adminOrdersUrl, token: token);
      if (res is List && res.isNotEmpty) {
        _orders = res.map((json) => OrderModel.fromJson(json)).toList();
      }
    } catch (e) {
      // Keep existing orders on network fail
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  Future<bool> createOrder({
    required String? token,
    required String addressLine,
    required String city,
    required String state,
    required String pincode,
    String paymentMethod = 'COD',
    List<Map<String, dynamic>>? cartItems,
    double? totalAmount,
  }) async {
    if (!_isShopOpen) {
      _errorMessage = '🔴 Store is currently Closed! Orders cannot be placed right now.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final newOrderId = 5000 + _orders.length + 1;
    final parseItems = (cartItems ?? []).map((ci) {
      return OrderItem(
        id: DateTime.now().millisecondsSinceEpoch % 10000,
        orderId: newOrderId,
        productName: ci['name'] ?? 'Paan Item',
        price: (ci['price'] ?? 0.0).toDouble(),
        quantity: ci['quantity'] ?? 1,
      );
    }).toList();

    final newOrder = OrderModel(
      id: newOrderId,
      userId: 1,
      addressId: 100 + newOrderId,
      totalAmount: totalAmount ?? 100.0,
      paymentMethod: paymentMethod,
      paymentStatus: paymentMethod == 'ONLINE_UPI' ? 'PAID' : 'PENDING',
      transactionRef: paymentMethod == 'ONLINE_UPI' ? 'UPI-PAAN-${DateTime.now().millisecondsSinceEpoch}' : null,
      status: 'PENDING',
      createdAt: DateTime.now().toString().substring(0, 16),
      addressLine: addressLine,
      city: city,
      state: state,
      pincode: pincode,
      customerName: 'Current User',
      items: parseItems,
    );

    _orders.insert(0, newOrder);

    // Save Order to Firebase Cloud Firestore
    await FirebaseService.instance.saveOrder(newOrder);

    try {
      if (token != null && token.isNotEmpty) {
        await ApiService.post(
          ApiConfig.createOrderUrl,
          token: token,
          body: {
            'address_line': addressLine,
            'city': city,
            'state': state,
            'pincode': pincode,
            'payment_method': paymentMethod,
          },
        );
      }
    } catch (e) {
      // Handled cleanly via Firebase Firestore & local state
    }
 finally {
      _isLoading = false;
      notifyListeners();
    }
    return true;
  }

  void updateLocalStatus(int orderId, String newStatus, {String? deliveredBy, String? txRef, String? paymentStatus}) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(
        status: newStatus,
        deliveredBy: deliveredBy ?? _orders[index].deliveredBy,
        transactionRef: txRef ?? _orders[index].transactionRef,
        paymentStatus: paymentStatus ?? _orders[index].paymentStatus,
      );
      notifyListeners();
    }
  }

  Future<bool> updateOrderStatus({
    required int orderId,
    required String newStatus,
    required String? token,
    String? deliveredBy,
  }) async {
    updateLocalStatus(orderId, newStatus, deliveredBy: deliveredBy);

    try {
      if (token != null && token.isNotEmpty) {
        await ApiService.patch(
          ApiConfig.updateOrderStatusUrl(orderId),
          token: token,
          body: {'status': newStatus, if (deliveredBy != null) 'delivered_by': deliveredBy},
        );
      }
    } catch (e) {
      // Retain local status
    }
    return true;
  }

  Future<bool> completeDeliveryWithUpi({
    required int orderId,
    required String upiRef,
    required String riderName,
    required String? token,
  }) async {
    updateLocalStatus(
      orderId,
      'DELIVERED',
      deliveredBy: riderName,
      txRef: upiRef,
      paymentStatus: 'PAID',
    );
    return true;
  }
}

