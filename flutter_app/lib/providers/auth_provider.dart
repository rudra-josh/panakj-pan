import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/firebase_service.dart';

class AuthProvider extends ChangeNotifier {


  User? _user;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;
  String _portalMode = 'customer'; // 'customer', 'seller', 'delivery', 'admin'

  User? get user => _user;
  String? get token => _token;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;
  bool get isAdmin => _user?.isAdmin ?? false;
  bool get isSeller => _user?.isSeller ?? false;
  bool get isDelivery => _user?.isDelivery ?? false;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get portalMode => _portalMode;

  AuthProvider() {
    _initAuth();
  }

  bool canAccessPortal(String mode) {
    if (mode == 'customer') return true;
    if (!isAuthenticated || _user == null) return false;
    final role = _user!.role.toLowerCase();
    if (role == 'admin') return true;
    if (mode == 'seller' && (role == 'seller' || role == 'merchant')) return true;
    if (mode == 'delivery' && (role == 'delivery' || role == 'rider')) return true;
    return false;
  }

  bool setPortalMode(String mode) {
    if (canAccessPortal(mode)) {
      _portalMode = mode;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> _initAuth() async {
    _isLoading = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('auth_token');
      final userDataStr = prefs.getString('user_data');
      _portalMode = prefs.getString('portal_mode') ?? 'customer';

      if (_token != null && userDataStr != null) {
        _user = User.fromJson(jsonDecode(userDataStr));
      }
    } catch (e) {
      _token = null;
      _user = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> loginSellerPasscode(String passcode) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 300));
    final trimmed = passcode.trim();
    if (trimmed == '123' || trimmed == 'seller123' || trimmed == '364710' || trimmed == 'admin123') {
      _user = User(
        id: 991,
        name: 'Pankajbhai Parlour Merchant',
        email: 'seller@paanparlour.com',
        phone: '+91 9876543210',
        role: 'seller',
      );
      _token = 'seller_mock_token_123';
      _portalMode = 'seller';
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _errorMessage = 'Invalid Seller passcode. Try 123 or 364710';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> loginDeliveryPasscode(String passcode) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 300));
    final trimmed = passcode.trim();
    if (trimmed == '123' || trimmed == 'raju123' || trimmed == 'rider123' || trimmed == '456' || trimmed == 'vikram123' || trimmed == '364710') {
      final name = (trimmed == '456' || trimmed == 'vikram123') 
          ? 'Delivery Boy #2 (Vikram Rider)' 
          : 'Delivery Boy #1 (Raju Botad)';
      _user = User(
        id: 992,
        name: name,
        email: 'rider@paanparlour.com',
        phone: '+91 9123456789',
        role: 'delivery',
      );
      _token = 'rider_mock_token_456';
      _portalMode = 'delivery';
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _errorMessage = 'Invalid Delivery Rider passcode. Try 123 or 456';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.post(
        ApiConfig.loginUrl,
        body: {'email': email, 'password': password},
      );

      _token = res['token'];
      _user = User.fromJson(res['user']);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', _token!);
      await prefs.setString('user_data', jsonEncode(_user!.toJson()));

      if (_user?.isAdmin ?? false) {
        _portalMode = 'admin';
      }

      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      final msg = e.toString().trim();
      _errorMessage = msg.isNotEmpty ? msg : 'Login failed. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<String?> sendRegisterOtp(String email, String name) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.post(
        ApiConfig.sendRegisterOtpUrl,
        body: {'email': email, 'name': name},
      );
      _isLoading = false;
      notifyListeners();
      return res['message'] ?? 'Verification OTP sent to your email address.';
    } catch (e) {
      final msg = e.toString().replaceAll('Exception: ', '').trim();
      _errorMessage = msg.isNotEmpty ? msg : 'Failed to send verification code.';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> register(String name, String email, String password, String phone, String otp) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.post(
        ApiConfig.registerUrl,
        body: {
          'name': name,
          'email': email,
          'password': password,
          'phone': phone,
          'otp': otp,
        },
      );

      _token = res['token'];
      _user = User.fromJson(res['user']);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', _token!);
      await prefs.setString('user_data', jsonEncode(_user!.toJson()));

      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      final msg = e.toString().replaceAll('Exception: ', '').trim();
      _errorMessage = msg.isNotEmpty ? msg : 'Registration failed. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<String?> forgotPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.post(
        ApiConfig.forgotPasswordUrl,
        body: {'email': email},
      );
      _isLoading = false;
      notifyListeners();
      return res['message'] ?? 'OTP code sent to your email address.';
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<String?> resetPassword(String email, String otp, String newPassword) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiService.post(
        ApiConfig.resetPasswordUrl,
        body: {'email': email, 'otp': otp, 'newPassword': newPassword},
      );
      _isLoading = false;
      notifyListeners();
      return res['message'] ?? 'Password reset successfully.';
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String email,
    required String phone,
    String? photoUrl,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      String? finalPhotoUrl = photoUrl ?? _user?.photoUrl;
      final userId = _user?.id ?? 1;

      if (finalPhotoUrl != null && finalPhotoUrl.isNotEmpty) {
        final uploaded = await FirebaseService.instance.uploadProfilePhoto(userId.toString(), finalPhotoUrl);
        if (uploaded != null) {
          finalPhotoUrl = uploaded;
        }
      }

      _user = User(
        id: userId,
        name: name,
        email: email,
        phone: phone,
        role: _user?.role ?? 'customer',
        photoUrl: finalPhotoUrl,
      );

      // Save to Firebase Firestore & Local Storage
      await FirebaseService.instance.saveUserProfile(_user!);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(_user!.toJson()));

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }



  Future<void> logout() async {
    _user = null;
    _token = null;
    _portalMode = 'customer';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
    await prefs.remove('portal_mode');
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}


