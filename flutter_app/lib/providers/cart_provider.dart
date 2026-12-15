import 'package:flutter/material.dart';
import '../config/api_config.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class CartProvider extends ChangeNotifier {
  List<CartItem> _items = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CartItem> get items => _items;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get totalItemCount => _items.length; // Counts unique product items / images in cart
  int get totalQuantitySum => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => _items.fold(0.0, (sum, item) => sum + item.totalPrice);

  Future<void> fetchCart(String? token, {bool showLoading = true}) async {
    if (token == null || token.isEmpty) {
      return;
    }

    if (showLoading) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }


    try {
      final res = await ApiService.get(ApiConfig.cartUrl, token: token);
      if (res != null && res['items'] is List) {
        final List fetched = res['items'];
        if (fetched.isNotEmpty) {
          _items = fetched.map((itemJson) => CartItem.fromJson(itemJson)).toList();
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addToCart(Product product, String? token, {int quantity = 1}) async {
    _isLoading = true;
    notifyListeners();

    // Update local cart state immediately so UI updates instantly
    final existingIndex = _items.indexWhere((item) => item.productId == product.id);
    if (existingIndex != -1) {
      final existing = _items[existingIndex];
      _items[existingIndex] = CartItem(
        id: existing.id,
        cartId: existing.cartId,
        productId: product.id,
        quantity: existing.quantity + quantity,
        product: product,
      );
    } else {
      _items.add(CartItem(
        id: DateTime.now().millisecondsSinceEpoch % 10000,
        cartId: 1,
        productId: product.id,
        quantity: quantity,
        product: product,
      ));
    }

    _isLoading = false;
    notifyListeners();

    // Sync with backend API if token is present
    if (token != null && token.isNotEmpty) {
      try {
        await ApiService.post(
          ApiConfig.cartUrl,
          token: token,
          body: {
            'product_id': product.id,
            'quantity': quantity,
          },
        );
      } catch (e) {
        _errorMessage = e.toString();
      }
    }

    return true;
  }

  Future<bool> updateQuantity(int productId, int quantity, String? token) async {
    if (quantity <= 0) {
      return removeFromCart(productId, token);
    }

    final index = _items.indexWhere((item) => item.productId == productId);
    if (index != -1) {
      final existing = _items[index];
      _items[index] = CartItem(
        id: existing.id,
        cartId: existing.cartId,
        productId: existing.productId,
        quantity: quantity,
        product: existing.product,
      );
      notifyListeners();
    }

    if (token != null && token.isNotEmpty) {
      try {
        await ApiService.post(
          ApiConfig.cartUrl,
          token: token,
          body: {
            'product_id': productId,
            'quantity': quantity,
          },
        );
      } catch (e) {
        _errorMessage = e.toString();
      }
    }

    return true;
  }

  Future<bool> removeFromCart(int productId, String? token) async {
    _items.removeWhere((item) => item.productId == productId);
    notifyListeners();

    if (token != null && token.isNotEmpty) {
      try {
        await ApiService.delete(
          ApiConfig.cartItemUrl(productId),
          token: token,
        );
      } catch (e) {
        _errorMessage = e.toString();
      }
    }

    return true;
  }

  void clearLocalCart() {
    _items = [];
    notifyListeners();
  }
}

