import 'package:flutter/material.dart';

import '../core/network/api_service.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';

class OrderProvider extends ChangeNotifier {
  final OrderService _service = OrderService();

  List<OrderModel> orders = [];
  bool loading = false;
  String? error;
  String filter = 'All';

  Future<void> load({String? status}) async {
    if (status != null) filter = status;
    loading = true;
    error = null;
    notifyListeners();
    try {
      orders = await _service.list(status: filter);
    } on ApiException catch (e) {
      error = e.message;
    }
    loading = false;
    notifyListeners();
  }

  /// Returns the created order, or throws ApiException.
  Future<OrderModel> place({required String addressId, required String paymentMethod, String? paymentId}) async {
    final o = await _service.place(addressId: addressId, paymentMethod: paymentMethod, paymentId: paymentId);
    orders.insert(0, o);
    notifyListeners();
    return o;
  }

  Future<OrderModel> fetch(String id) => _service.get(id);

  Future<OrderModel> cancel(String id) async {
    final o = await _service.cancel(id);
    final i = orders.indexWhere((e) => e.id == id);
    if (i != -1) orders[i] = o;
    notifyListeners();
    return o;
  }

  void reset() {
    orders = [];
    filter = 'All';
    error = null;
    notifyListeners();
  }
}
