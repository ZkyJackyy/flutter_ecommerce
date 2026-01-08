class CartItem {
  final int id;
  final int productId;
  final String name;
  final double price;
  final int quantity;
  final String imageUrl;

  CartItem({
    required this.id,
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.imageUrl,
  });

  // Factory untuk convert dari JSON backend ke Dart Object
  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'] ?? 0,
      productId: json['product_id'] ?? 0,
      name: json['name'] ?? '',
      price: (json['price'] is int) 
          ? (json['price'] as int).toDouble() 
          : (json['price'] ?? 0.0).toDouble(),
      quantity: json['quantity'] ?? 1,
      imageUrl: json['image_url'] ?? 'https://via.placeholder.com/150',
    );
  }
}

class Cart {
  final List<CartItem> items;
  final double total;

  Cart({required this.items, required this.total});

  factory Cart.fromJson(Map<String, dynamic> json) {
    var list = json['items'] as List;
    List<CartItem> itemsList = list.map((i) => CartItem.fromJson(i)).toList();

    return Cart(
      items: itemsList,
      total: (json['total'] is int) 
          ? (json['total'] as int).toDouble() 
          : (json['total'] ?? 0.0).toDouble(),
    );
  }
}