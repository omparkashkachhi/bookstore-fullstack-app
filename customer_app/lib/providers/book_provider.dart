import 'package:flutter/material.dart';

import '../core/network/api_service.dart';
import '../models/book_model.dart';
import '../services/book_service.dart';

/// Holds the data of the Home screen (loaded with ONE request for speed).
class BookProvider extends ChangeNotifier {
  final BookService _service = BookService();

  List<BannerModel> banners = [];
  List<CategoryModel> categories = [];
  List<Book> bestsellers = [];
  List<Book> newArrivals = [];
  bool loading = false;
  bool loaded = false;
  String? error;

  Future<void> loadHome({bool force = false}) async {
    if (loading || (loaded && !force)) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final d = await _service.home();
      banners = d.banners;
      categories = d.categories;
      bestsellers = d.bestsellers;
      newArrivals = d.newArrivals;
      loaded = true;
    } on ApiException catch (e) {
      error = e.message;
    }
    loading = false;
    notifyListeners();
  }

  void reset() {
    banners = [];
    categories = [];
    bestsellers = [];
    newArrivals = [];
    loaded = false;
    error = null;
    notifyListeners();
  }
}


