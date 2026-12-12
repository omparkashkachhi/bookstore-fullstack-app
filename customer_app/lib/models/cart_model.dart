import 'book_model.dart';

double _d(dynamic v) => (v is num) ? v.toDouble() : double.tryParse('$v') ?? 0;

class CartItem {
  final Book book;
  final int quantity;
  final double lineTotal;
  CartItem({required this.book, required this.quantity, required this.lineTotal});

  factory CartItem.fromJson(Map<String, dynamic> j) => CartItem(
        book: Book.fromJson(Map<String, dynamic>.from(j['book'])),
        quantity: (j['quantity'] as num?)?.toInt() ?? 1,
        lineTotal: _d(j['lineTotal']),
      );
}

class CartModel {
  final List<CartItem> items;
  final int totalItems;
  final double totalAmount;
  CartModel({required this.items, required this.totalItems, required this.totalAmount});

  factory CartModel.empty() => CartModel(items: [], totalItems: 0, totalAmount: 0);

  factory CartModel.fromJson(Map<String, dynamic> j) => CartModel(
        items: (j['items'] as List? ?? []).map((e) => CartItem.fromJson(Map<String, dynamic>.from(e))).toList(),
        totalItems: (j['totalItems'] as num?)?.toInt() ?? 0,
        totalAmount: _d(j['totalAmount']),
      );
}
