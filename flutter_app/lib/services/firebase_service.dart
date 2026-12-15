import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import '../firebase_options.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/user.dart';

class FirebaseService {
  static final FirebaseService instance = FirebaseService._internal();
  FirebaseService._internal();

  bool _isFirebaseInitialized = false;
  bool get isInitialized => _isFirebaseInitialized;

  FirebaseFirestore? _db;
  FirebaseStorage? _storage;

  Future<void> initialize() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      _db = FirebaseFirestore.instance;
      _storage = FirebaseStorage.instance;
      _isFirebaseInitialized = true;
      debugPrint("🔥 Firebase Storage & Firestore Initialized (Project: device-streaming-1cce51be)!");
    } catch (e) {
      debugPrint("ℹ️ Firebase Initialization Note: $e");
      _isFirebaseInitialized = false;
    }
  }

  // --- USER PROFILE STORAGE ---
  Future<void> saveUserProfile(User user) async {
    if (!_isFirebaseInitialized || _db == null) return;
    try {
      await _db!.collection('users').doc(user.id.toString()).set(
        user.toJson(),
        SetOptions(merge: true),
      );
      debugPrint("🔥 User Profile saved to Firebase Firestore: ${user.name}");
    } catch (e) {
      debugPrint("Firebase saveUserProfile error: $e");
    }
  }

  Future<User?> getUserProfile(String userId) async {
    if (!_isFirebaseInitialized || _db == null) return null;
    try {
      final doc = await _db!.collection('users').doc(userId).get();
      if (doc.exists && doc.data() != null) {
        return User.fromJson(doc.data()!);
      }
    } catch (e) {
      debugPrint("Firebase getUserProfile error: $e");
    }
    return null;
  }

  // --- PROFILE PHOTO FIREBASE STORAGE ---
  Future<String?> uploadProfilePhoto(String userId, String filePath) async {
    if (filePath.isEmpty) return filePath;
    if (filePath.startsWith('http://') || filePath.startsWith('https://')) {
      return filePath;
    }
    if (!_isFirebaseInitialized || _storage == null) return filePath;

    try {
      if (!kIsWeb) {
        final file = File(filePath);
        if (!file.existsSync()) return filePath;

        final ref = _storage!.ref().child('profile_photos').child('$userId.jpg');
        final uploadTask = await ref.putFile(file);
        final downloadUrl = await uploadTask.ref.getDownloadURL();
        debugPrint("🔥 Photo uploaded to Firebase Storage: $downloadUrl");
        return downloadUrl;
      }
    } catch (e) {
      debugPrint("Firebase Storage upload error: $e");
    }
    return filePath;
  }

  // --- ORDERS STORAGE ---
  Future<bool> saveOrder(OrderModel order) async {
    if (!_isFirebaseInitialized || _db == null) return true;
    try {
      await _db!.collection('orders').doc(order.id.toString()).set(order.toJson());
      debugPrint("🔥 Order saved to Firebase Firestore: #${order.id}");
      return true;
    } catch (e) {
      debugPrint("Firebase saveOrder error: $e");
      return false;
    }
  }

  Stream<List<OrderModel>> streamOrders({int? userId}) {
    if (!_isFirebaseInitialized || _db == null) {
      return Stream.value([]);
    }
    try {
      Query query = _db!.collection('orders').orderBy('createdAt', descending: true);
      if (userId != null) {
        query = query.where('userId', isEqualTo: userId);
      }
      return query.snapshots().map((snapshot) {
        return snapshot.docs
            .map((doc) => OrderModel.fromJson(doc.data() as Map<String, dynamic>))
            .toList();
      });
    } catch (e) {
      return Stream.value([]);
    }
  }

  // --- PRODUCTS CATALOG FIREBASE STORAGE ---
  Future<void> saveProducts(List<Product> products) async {
    if (!_isFirebaseInitialized || _db == null) return;
    try {
      final batch = _db!.batch();
      for (final p in products) {
        final docRef = _db!.collection('products').doc(p.id.toString());
        batch.set(docRef, p.toJson(), SetOptions(merge: true));
      }
      await batch.commit();
      debugPrint("🔥 Synced ${products.length} products to Firebase Firestore");
    } catch (e) {
      debugPrint("Firebase saveProducts error: $e");
    }
  }

  Stream<List<Product>> streamProducts() {
    if (!_isFirebaseInitialized || _db == null) {
      return Stream.value([]);
    }
    try {
      return _db!.collection('products').snapshots().map((snapshot) {
        return snapshot.docs
            .map((doc) => Product.fromJson(doc.data() as Map<String, dynamic>))
            .toList();
      });
    } catch (e) {
      return Stream.value([]);
    }
  }
}
