import 'product.dart';

class CartItem {
  final int id;
  final int cartId;
  final int productId;
  final int quantity;
  final Product product;

  CartItem({
    required this.id,
    required this.cartId,
    required this.productId,
    required this.quantity,
    required this.product,
  });

  double get totalPrice => product.price * quantity;

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      cartId: json['cart_id'] is int
          ? json['cart_id']
          : int.parse(json['cart_id'].toString()),
      productId: json['product_id'] is int
          ? json['product_id']
          : int.parse(json['product_id'].toString()),
      quantity: json['quantity'] is int
          ? json['quantity']
          : int.parse(json['quantity'].toString()),
      product: Product.fromJson(json['product'] ?? json),
    );
  }
}
