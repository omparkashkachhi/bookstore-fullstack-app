import 'package:flutter/material.dart';

import '../core/network/api_service.dart';
import '../models/book_model.dart';
import '../services/wishlist_service.dart';

class WishlistProvider extends ChangeNotifier {
  final WishlistService _service = WishlistService();

  List<Book> books = [];
  bool loading = false;
  String? error;

  bool isWished(String id) => books.any((b) => b.id == id);

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      books = await _service.get();
    } on ApiException catch (e) {
      error = e.message;
    }
    loading = false;
    notifyListeners();
  }

  /// Optimistic toggle: UI updates instantly, rolls back if the server fails.
  Future<String?> toggle(Book book) async {
    final before = List<Book>.from(books);
    if (isWished(book.id)) {
      books.removeWhere((b) => b.id == book.id);
    } else {
      books.insert(0, book);
    }
    notifyListeners();
    try {
      await _service.toggle(book.id);
      return null;
    } on ApiException catch (e) {
      books = before;
      notifyListeners();
      return e.message;
    }
  }

  Future<void> clear() async {
    final before = List<Book>.from(books);
    books = [];
    notifyListeners();
    try {
      await _service.clear();
    } on ApiException {
      books = before;
      notifyListeners();
    }
  }

  void reset() {
    books = [];
    error = null;
    notifyListeners();
  }
}
