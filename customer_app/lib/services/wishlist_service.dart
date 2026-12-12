import '../core/network/api_service.dart';
import '../models/book_model.dart';

class WishlistService {
  final _api = ApiService.instance;

  Future<List<Book>> get() async => Book.list((await _api.get('/profile/wishlist'))['books']);

  Future<void> toggle(String bookId) => _api.post('/profile/wishlist/$bookId');

  Future<void> clear() => _api.delete('/profile/wishlist');
}
