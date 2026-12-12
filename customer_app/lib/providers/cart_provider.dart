import 'package:flutter/material.dart';

import '../core/network/api_service.dart';
import '../models/cart_model.dart';
import '../services/cart_service.dart';

class CartProvider extends ChangeNotifier {
  final CartService _service = CartService();

  CartModel cart = CartModel.empty();
  bool loading = false;
  String? error;

  int get count => cart.totalItems;
  bool contains(String bookId) => cart.items.any((i) => i.book.id == bookId);

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      cart = await _service.get();
    } on ApiException catch (e) {
      error = e.message;
    }
    loading = false;
    notifyListeners();
  }

  /// Returns null on success or an error message.
  Future<String?> _apply(Future<CartModel> Function() action) async {
    try {
      cart = await action();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> add(String bookId, [int qty = 1]) => _apply(() => _service.add(bookId, qty));
  Future<String?> setQuantity(String bookId, int qty) => _apply(() => _service.setQuantity(bookId, qty));
  Future<String?> remove(String bookId) => _apply(() => _service.remove(bookId));
  Future<String?> clear() => _apply(() => _service.clear());

  void reset() {
    cart = CartModel.empty();
    error = null;
    notifyListeners();
  }
}
