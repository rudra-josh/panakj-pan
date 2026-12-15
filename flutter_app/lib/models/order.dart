class OrderItem {
  final int id;
  final int orderId;
  final int? productId;
  final String productName;
  final double price;
  final int quantity;

  OrderItem({
    required this.id,
    required this.orderId,
    this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      orderId: json['order_id'] is int
          ? json['order_id']
          : int.tryParse(json['order_id']?.toString() ?? '0') ?? 0,
      productId: json['product_id'] != null
          ? (json['product_id'] is int
              ? json['product_id']
              : int.tryParse(json['product_id'].toString()))
          : null,
      productName: json['product_name'] ?? json['name'] ?? '',
      price: json['price'] != null
          ? (double.tryParse(json['price'].toString()) ?? 0.0)
          : 0.0,
      quantity: json['quantity'] is int
          ? json['quantity']
          : (int.tryParse(json['quantity']?.toString() ?? '1') ?? 1),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'product_id': productId,
      'product_name': productName,
      'price': price,
      'quantity': quantity,
    };
  }
}

class OrderModel {
  final int id;
  final int userId;
  final int addressId;
  final double totalAmount;
  final String paymentMethod; // COD or ONLINE_UPI
  final String paymentStatus; // PENDING, PAID, FAILED
  final String? transactionRef;
  final String status; // PENDING, ACCEPTED, PREPARING, OUT_FOR_DELIVERY, DELIVERED, CANCELLED
  final String createdAt;
  final String? addressLine;
  final String? city;
  final String? state;
  final String? pincode;
  final String? customerName;
  final String? customerEmail;
  final String? customerPhone;
  final String? deliveredBy;
  final List<OrderItem> items;

  OrderModel({
    required this.id,
    required this.userId,
    required this.addressId,
    required this.totalAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    this.transactionRef,
    required this.status,
    required this.createdAt,
    this.addressLine,
    this.city,
    this.state,
    this.pincode,
    this.customerName,
    this.customerEmail,
    this.customerPhone,
    this.deliveredBy,
    required this.items,
  });

  OrderModel copyWith({
    int? id,
    int? userId,
    int? addressId,
    double? totalAmount,
    String? paymentMethod,
    String? paymentStatus,
    String? transactionRef,
    String? status,
    String? createdAt,
    String? addressLine,
    String? city,
    String? state,
    String? pincode,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
    String? deliveredBy,
    List<OrderItem>? items,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      addressId: addressId ?? this.addressId,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      transactionRef: transactionRef ?? this.transactionRef,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      addressLine: addressLine ?? this.addressLine,
      city: city ?? this.city,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      customerPhone: customerPhone ?? this.customerPhone,
      deliveredBy: deliveredBy ?? this.deliveredBy,
      items: items ?? this.items,
    );
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    List<OrderItem> parseItems = [];
    if (json['items'] != null && json['items'] is List) {
      parseItems = (json['items'] as List)
          .map((itemJson) => OrderItem.fromJson(itemJson as Map<String, dynamic>))
          .toList();
    }

    return OrderModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      userId: json['user_id'] is int
          ? json['user_id']
          : int.tryParse(json['user_id']?.toString() ?? '0') ?? 0,
      addressId: json['address_id'] is int
          ? json['address_id']
          : (json['address_id'] != null
              ? (int.tryParse(json['address_id'].toString()) ?? 0)
              : 0),
      totalAmount: json['total_amount'] != null
          ? (double.tryParse(json['total_amount'].toString()) ?? 0.0)
          : 0.0,
      paymentMethod: json['payment_method'] ?? 'COD',
      paymentStatus: json['payment_status'] ?? 'PENDING',
      transactionRef: json['transaction_ref'],
      status: json['status'] ?? 'PENDING',
      createdAt: json['created_at'] ?? '',
      addressLine: json['address_line'],
      city: json['city'],
      state: json['state'],
      pincode: json['pincode'],
      customerName: json['customer_name'] ?? json['user_name'],
      customerEmail: json['customer_email'] ?? json['user_email'],
      customerPhone: json['customer_phone'] ?? json['user_phone'],
      deliveredBy: json['delivered_by'] ?? json['deliveredBy'],
      items: parseItems,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'address_id': addressId,
      'total_amount': totalAmount,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      'transaction_ref': transactionRef,
      'status': status,
      'created_at': createdAt,
      'address_line': addressLine,
      'city': city,
      'state': state,
      'pincode': pincode,
      'customer_name': customerName,
      'customer_email': customerEmail,
      'customer_phone': customerPhone,
      'delivered_by': deliveredBy,
      'items': items.map((i) => i.toJson()).toList(),
    };
  }
}
