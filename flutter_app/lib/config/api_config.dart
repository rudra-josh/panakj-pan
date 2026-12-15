import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConfig {
  static String? _customBaseUrl;

  /// Sets a custom base URL at runtime.
  static void setBaseUrl(String url) {
    _customBaseUrl = url.trim();
  }

  // Configurable base URL for connecting to Node.js backend
  static String get baseUrl {
    if (_customBaseUrl != null && _customBaseUrl!.isNotEmpty) {
      return _customBaseUrl!;
    }

    // Check for compile-time defined API URL: flutter run --dart-define=API_URL=http://...
    const String envUrl = String.fromEnvironment('API_URL');
    if (envUrl.isNotEmpty) {
      return envUrl;
    }

    // Default to localhost:5000 (works on Physical Android Devices via ADB reverse, Emulators & Web)
    return 'http://localhost:5000/api';
  }

  // Auth endpoints
  static String get sendRegisterOtpUrl => '$baseUrl/auth/send-register-otp';
  static String get loginUrl => '$baseUrl/auth/login';
  static String get registerUrl => '$baseUrl/auth/register';
  static String get forgotPasswordUrl => '$baseUrl/auth/forgot-password';
  static String get resetPasswordUrl => '$baseUrl/auth/reset-password';

  // Product endpoints
  static String get productsUrl => '$baseUrl/products';
  static String get categoriesUrl => '$baseUrl/products/categories';
  static String productDetailUrl(int id) => '$baseUrl/products/$id';

  // Cart endpoints
  static String get cartUrl => '$baseUrl/cart';
  static String cartItemUrl(int productId) => '$baseUrl/cart/$productId';

  // Order endpoints
  static String get createOrderUrl => '$baseUrl/orders';
  static String get myOrdersUrl => '$baseUrl/orders/my';
  static String get adminOrdersUrl => '$baseUrl/orders/admin/all';
  static String updateOrderStatusUrl(int orderId) =>
      '$baseUrl/orders/$orderId/status';

  // Supported Pincodes & City (matches backend configuration)
  static const List<String> defaultSupportedPincodes = [
    '364710',
  ];
  static const String defaultSupportedCity = 'Botad';

  static bool isPincodeSupported(String pincode) {
    return defaultSupportedPincodes.contains(pincode.trim());
  }
}

