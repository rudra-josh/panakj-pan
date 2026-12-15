import 'package:flutter/material.dart';
import '../config/api_config.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/firebase_service.dart';

class ProductProvider extends ChangeNotifier {

  List<Product> _products = [
    Product(
      id: 101,
      name: 'Royal Shahi Meetha Paan',
      description: 'Fresh betel leaf filled with aromatic Gulkand, sweet saunf, coconut powder, saffron, and silver leaf vark.',
      price: 60.00,
      categoryName: 'Royal Meetha',
      imageUrl: 'https://images.unsplash.com/photo-1626777552726-4a6b54c97e46?auto=format&fit=crop&w=600&q=80',
      tag: 'Bestseller',
      rating: 4.9,
      isAvailable: true,
    ),
    Product(
      id: 102,
      name: 'Belgian Chocolate Paan',
      description: 'Crisp betel leaf stuffed with sweet mukhwas, enrobed in rich Belgian dark chocolate and colorful sprinkles.',
      price: 80.00,
      categoryName: 'Chocolate & Dessert',
      imageUrl: 'https://images.unsplash.com/photo-1548848221-0c2e497ed557?auto=format&fit=crop&w=600&q=80',
      tag: 'Popular',
      rating: 4.8,
      isAvailable: true,
    ),
    Product(
      id: 103,
      name: 'Exotic Fire Flame Paan',
      description: 'A thrilling culinary experience! Infused with flaming aromatic cloves, cardamom, and secret digestive spices.',
      price: 100.00,
      categoryName: 'Fire & Exotic',
      imageUrl: 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=600&q=80',
      tag: 'Exotic Special',
      rating: 5.0,
      isAvailable: true,
    ),
    Product(
      id: 104,
      name: 'Banarasi Silver Leaf Special',
      description: 'Traditional Banarasi leaf with crushed almonds, cashews, tutty-fruity, and edible pure silver vark.',
      price: 75.00,
      categoryName: 'Royal Meetha',
      imageUrl: 'https://images.unsplash.com/photo-1626777552726-4a6b54c97e46?auto=format&fit=crop&w=600&q=80',
      tag: 'Classic',
      rating: 4.7,
      isAvailable: true,
    ),
    Product(
      id: 105,
      name: 'Ice Burst Mint Paan',
      description: 'Refreshing menthol and cooling peppermint crystals blended with sweet Gulkand for an instant icy fresh breath.',
      price: 65.00,
      categoryName: 'Royal Meetha',
      imageUrl: 'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd?auto=format&fit=crop&w=600&q=80',
      tag: 'Cooling',
      rating: 4.6,
      isAvailable: true,
    ),
    Product(
      id: 106,
      name: 'Royal Shahi Mukhwas Box',
      description: 'Premium mix of roasted fennel seeds, melon seeds, dates, almonds, and rose petal preserves.',
      price: 150.00,
      categoryName: 'Paan Masala & Mukhwas',
      imageUrl: 'https://images.unsplash.com/photo-1599490659213-e2b9527bd087?auto=format&fit=crop&w=600&q=80',
      tag: 'Gift Pack',
      rating: 4.9,
      isAvailable: true,
    ),
    Product(
      id: 107,
      name: 'Thums Up Chilled Can (300ml)',
      description: 'Ice cold carbonated cola drink with strong fizzy punch. Delivered ice cold.',
      price: 40.00,
      categoryName: 'Soft Drinks & Cold Beverages',
      imageUrl: 'https://images.unsplash.com/photo-1622483767028-3f66f32aef97?auto=format&fit=crop&w=600&q=80',
      tag: 'Ice Cold',
      rating: 4.8,
      isAvailable: true,
    ),
    Product(
      id: 108,
      name: 'Red Bull Energy Drink (250ml)',
      description: 'Vitalizes body and mind. Premium chilled energy drink.',
      price: 125.00,
      categoryName: 'Soft Drinks & Cold Beverages',
      imageUrl: 'https://images.unsplash.com/photo-1622543925917-763c34d1a86e?auto=format&fit=crop&w=600&q=80',
      tag: 'Chilled',
      rating: 4.9,
      isAvailable: true,
    ),
    Product(
      id: 109,
      name: 'Rajnigandha Premium Paan Masala',
      description: 'Blended with saffron, cardamom, and premium betel nut flakes.',
      price: 50.00,
      categoryName: 'Paan Masala & Mukhwas',
      imageUrl: 'https://images.unsplash.com/photo-1599490659213-e2b9527bd087?auto=format&fit=crop&w=600&q=80',
      tag: 'Premium',
      rating: 4.8,
      isAvailable: true,
    ),
    Product(
      id: 110,
      name: 'Classic Milds Cigarettes (Pack of 10)',
      description: 'Sealed pack of premium fine tobacco cigarettes.',
      price: 180.00,
      categoryName: 'Tobacco & Premium Cigars',
      imageUrl: 'https://images.unsplash.com/photo-1527061011665-3652c757a4d4?auto=format&fit=crop&w=600&q=80',
      tag: 'Sealed Pack',
      rating: 4.7,
      isAvailable: true,
    )
  ];

  List<Category> _categories = [
    Category(id: 1, name: 'Royal Meetha', icon: 'favorite'),
    Category(id: 2, name: 'Chocolate & Dessert', icon: 'cake'),
    Category(id: 3, name: 'Fire & Exotic', icon: 'local_fire_department'),
    Category(id: 4, name: 'Paan Masala & Mukhwas', icon: 'spa'),
    Category(id: 5, name: 'Soft Drinks & Cold Beverages', icon: 'local_drink'),
    Category(id: 6, name: 'Tobacco & Premium Cigars', icon: 'smoking_rooms'),
  ];

  bool _isLoading = false;
  String? _errorMessage;
  String _selectedCategory = 'All';
  String _searchQuery = '';

  ProductProvider() {
    fetchProductsAndCategories();
  }

  List<Product> get products {
    return _products.where((p) {
      final matchesCategory = _selectedCategory == 'All' ||
          (p.categoryName != null &&
              p.categoryName!.toLowerCase().trim() == _selectedCategory.toLowerCase().trim());
      final matchesSearch = p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.description.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  List<Product> get allProducts => _products;
  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  Future<void> fetchProductsAndCategories({bool showLoading = true}) async {
    if (showLoading) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      // Sync products catalog with Firebase Cloud Firestore
      await FirebaseService.instance.saveProducts(_products);

      final productsRes = await ApiService.get(ApiConfig.productsUrl);
      if (productsRes is List && productsRes.isNotEmpty) {
        _products = productsRes.map((json) => Product.fromJson(json)).toList();
        await FirebaseService.instance.saveProducts(_products);
      }

      final categoriesRes = await ApiService.get(ApiConfig.categoriesUrl);
      if (categoriesRes is List && categoriesRes.isNotEmpty) {
        _categories = categoriesRes.map((json) => Category.fromJson(json)).toList();
      }
    } catch (e) {
      // Retain catalog on offline fallback
    } finally {

      _isLoading = false;
      notifyListeners();
    }
  }


  void selectCategory(String categoryName) {
    _selectedCategory = categoryName;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleStockLocally(int productId) {
    final idx = _products.indexWhere((p) => p.id == productId);
    if (idx != -1) {
      final current = _products[idx];
      _products[idx] = current.copyWith(isAvailable: !current.isAvailable);
      notifyListeners();
    }
  }

  void updatePriceLocally(int productId, double newPrice) {
    final idx = _products.indexWhere((p) => p.id == productId);
    if (idx != -1) {
      _products[idx] = _products[idx].copyWith(price: newPrice);
      notifyListeners();
    }
  }

  void addProductLocally(Product newProd) {
    _products.insert(0, newProd);
    notifyListeners();
  }

  Future<bool> toggleAvailability(int productId, bool currentStatus, String? token) async {
    toggleStockLocally(productId);
    try {
      final product = _products.firstWhere((p) => p.id == productId);
      await ApiService.put(
        ApiConfig.productDetailUrl(productId),
        token: token,
        body: {
          'name': product.name,
          'description': product.description,
          'price': product.price,
          'category_id': product.categoryId,
          'image_url': product.imageUrl,
          'is_available': !currentStatus,
        },
      );
      return true;
    } catch (e) {
      return true;
    }
  }
}

