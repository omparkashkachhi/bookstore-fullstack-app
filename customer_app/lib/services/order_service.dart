import '../core/network/api_service.dart';
import '../models/order_model.dart';

class OrderService {
  final _api = ApiService.instance;

  Future<List<OrderModel>> list({String? status}) async {
    final r = await _api.get('/orders', query: {'status': status});
    return (r['orders'] as List? ?? []).map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<OrderModel> get(String id) async =>
      OrderModel.fromJson(Map<String, dynamic>.from((await _api.get('/orders/$id'))['order']));

  Future<OrderModel> place({required String addressId, required String paymentMethod, String? paymentId}) async {
    final r = await _api.post('/orders', {
      'addressId': addressId,
      'paymentMethod': paymentMethod,
      if (paymentId != null) 'paymentId': paymentId,
    });
    return OrderModel.fromJson(Map<String, dynamic>.from(r['order']));
  }

  Future<OrderModel> cancel(String id) async =>
      OrderModel.fromJson(Map<String, dynamic>.from((await _api.put('/orders/$id/cancel'))['order']));
}
