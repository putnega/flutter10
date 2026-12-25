class CartItemModel {
  CartItemModel({
    required this.id,
    required this.productId,
    required this.image,
    required this.name,
    required this.price,
    required this.unit,
    this.qty = 0,
  });

  final int id;
  final String productId;
  final String image;
  final String name;
  final double price;
  final String unit;
  double qty;
}

class ProductModel {
  ProductModel({
    required this.id,
    required this.productId,
    required this.image,
    required this.name,
    required this.price,
    required this.unit,
    this.qty = 0,
    required this.discount,
    this.desc = '',
    this.stock = 0,
  });

  final int id;
  final String productId;
  final String image;
  final String name;
  final double price;
  final String unit;
  final double discount;
  final String desc;
  final double stock;
  double qty;

  ProductModel copyWith({
    int? id,
    String? productId,
    String? image,
    String? name,
    double? price,
    String? unit,
    double? discount,
    String? desc,
    double? stock,
    double? qty,
  }) {
    return ProductModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      image: image ?? this.image,
      name: name ?? this.name,
      price: price ?? this.price,
      unit: unit ?? this.unit,
      discount: discount ?? this.discount,
      desc: desc ?? this.desc,
      stock: stock ?? this.stock,
      qty: qty ?? this.qty,
    );
  }

  CartItemModel toCartItem() {
    return CartItemModel(
      id: id,
      productId: productId,
      image: image,
      name: name,
      price: price,
      unit: unit,
      qty: qty,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_id': productId,
      'image': image,
      'name': name,
      'price': price,
      'unit': unit,
      'discount': discount,
      'description': desc,
      'stock': stock,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
  return ProductModel(
    id: map['id'],
    productId: map['product_id'],
    image: map['image'],
    name: map['name'],
    price: (map['price'] as num).toDouble(),
    unit: map['unit'],
    discount: (map['discount'] as num?)?.toDouble() ?? 0.0,
    desc: map['description']?.toString() ?? '',
    stock: (map['stock'] as num?)?.toDouble() ?? 0.0,
  );
}
}