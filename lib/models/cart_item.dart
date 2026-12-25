import 'package:kasirku51/models/product_model.dart';

class CartItem {
  final String id;
  final String title;
  final double price;
  int quantity;

  CartItem({
    required this.id,
    required this.title,
    required this.price,
    this.quantity = 1,
  });

  String? get unit => null;

  String? get image => null;

  String get name => title;

  int get qty => quantity;

  ProductModel? get product => null;
}