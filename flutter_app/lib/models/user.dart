class User {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String role; // 'customer' or 'admin'
  final String? photoUrl;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    this.photoUrl,
  });

  bool get isAdmin => role.toLowerCase() == 'admin';
  bool get isSeller => role.toLowerCase() == 'seller' || role.toLowerCase() == 'admin';
  bool get isDelivery => role.toLowerCase() == 'delivery' || role.toLowerCase() == 'rider';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      role: json['role'] ?? 'customer',
      photoUrl: json['photoUrl'] ?? json['avatar'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'photoUrl': photoUrl,
    };
  }
}
