import '../core/network/api_service.dart';
import '../models/book_model.dart';

class BookPage {
  final List<Book> books;
  final int page;
  final int pages;
  final int total;
  BookPage(this.books, this.page, this.pages, this.total);
}

class HomeData {
  final List<BannerModel> banners;
  final List<CategoryModel> categories;
  final List<Book> bestsellers;
  final List<Book> newArrivals;
  HomeData(this.banners, this.categories, this.bestsellers, this.newArrivals);
}

class BookService {
  final _api = ApiService.instance;

  Future<HomeData> home() async {
    final r = await _api.get('/home');
    return HomeData(
      (r['banners'] as List? ?? []).map((e) => BannerModel.fromJson(Map<String, dynamic>.from(e))).toList(),
      (r['categories'] as List? ?? []).map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e))).toList(),
      Book.list(r['bestsellers']),
      Book.list(r['newArrivals']),
    );
  }

  Future<BookPage> search({
    String? q,
    String? genre,
    String? sort,
    double? minPrice,
    double? maxPrice,
    bool bestseller = false,
    int page = 1,
    int limit = 12,
  }) async {
    final r = await _api.get('/books', query: {
      'q': q,
      'genre': genre,
      'sort': sort,
      'minPrice': minPrice,
      'maxPrice': maxPrice,
      'bestseller': bestseller ? 'true' : null,
      'page': page,
      'limit': limit,
    });
    return BookPage(Book.list(r['books']), (r['page'] as num?)?.toInt() ?? 1, (r['pages'] as num?)?.toInt() ?? 1,
        (r['total'] as num?)?.toInt() ?? 0);
  }

  Future<({Book book, List<Book> related})> details(String id) async {
    final r = await _api.get('/books/$id');
    return (book: Book.fromJson(Map<String, dynamic>.from(r['book'])), related: Book.list(r['related']));
  }

  Future<List<ReviewModel>> reviews(String bookId) async {
    final r = await _api.get('/books/$bookId/reviews');
    return (r['reviews'] as List? ?? []).map((e) => ReviewModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<void> addReview(String bookId, int rating, String comment) =>
      _api.post('/books/$bookId/reviews', {'rating': rating, 'comment': comment});

  Future<ReviewModel> toggleLike(String reviewId) async {
    final r = await _api.post('/reviews/$reviewId/like');
    return ReviewModel.fromJson(Map<String, dynamic>.from(r['review']));
  }

  Future<List<String>> categoryNames() async {
    final r = await _api.get('/categories');
    return (r['categories'] as List? ?? []).map((e) => '${e['name']}').toList();
  }
}
