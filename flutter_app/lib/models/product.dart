class Product {
  final int id;
  final int? categoryId;
  final String? categoryName;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final bool isAvailable;

  final String? tag;
  final double rating;

  Product({
    required this.id,
    this.categoryId,
    this.categoryName,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.isAvailable = true,
    this.tag,
    this.rating = 4.8,
  });

  Product copyWith({
    int? id,
    int? categoryId,
    String? categoryName,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    bool? isAvailable,
    String? tag,
    double? rating,
  }) {
    return Product(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
      tag: tag ?? this.tag,
      rating: rating ?? this.rating,
    );
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      categoryId: json['category_id'] != null
          ? (json['category_id'] is int
              ? json['category_id']
              : int.tryParse(json['category_id'].toString()))
          : null,
      categoryName: json['category_name'] ?? json['category'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: json['price'] != null
          ? (double.tryParse(json['price'].toString()) ?? 0.0)
          : 0.0,
      imageUrl: json['image_url'] ?? json['image'] ?? json['imageUrl'] ?? '',
      isAvailable: json['is_available'] == 1 ||
          json['is_available'] == true ||
          json['isAvailable'] == true ||
          json['is_available'] == null,
      tag: json['tag'],
      rating: json['rating'] != null ? (double.tryParse(json['rating'].toString()) ?? 4.8) : 4.8,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'category_name': categoryName,
      'name': name,
      'description': description,
      'price': price,
      'image_url': imageUrl,
      'is_available': isAvailable,
      'tag': tag,
      'rating': rating,
    };
  }
}

