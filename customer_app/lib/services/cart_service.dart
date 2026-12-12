import '../core/network/api_service.dart';
import '../models/cart_model.dart';

class CartService {
  final _api = ApiService.instance;

  CartModel _parse(Map<String, dynamic> r) => CartModel.fromJson(Map<String, dynamic>.from(r['cart']));

  Future<CartModel> get() async => _parse(await _api.get('/cart'));
  Future<CartModel> add(String bookId, [int qty = 1]) async =>
      _parse(await _api.post('/cart', {'bookId': bookId, 'quantity': qty}));
  Future<CartModel> setQuantity(String bookId, int qty) async =>
      _parse(await _api.put('/cart/$bookId', {'quantity': qty}));
  Future<CartModel> remove(String bookId) async => _parse(await _api.delete('/cart/$bookId'));
  Future<CartModel> clear() async => _parse(await _api.delete('/cart'));
}
