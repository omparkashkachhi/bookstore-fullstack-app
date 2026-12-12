import '../app/app_config.dart';

double _d(dynamic v) => (v is num) ? v.toDouble() : double.tryParse('$v') ?? 0;
int _i(dynamic v) => (v is num) ? v.toInt() : int.tryParse('$v') ?? 0;

String _fixUrl(String? url) {
  if (url == null || url.isEmpty) return '';
  
  // Real device fix: Replace emulator-only IP with actual baseUrl from AppConfig
  if (url.contains('10.0.2.2')) {
    return url.replaceAll('http://10.0.2.2:5000', AppConfig.rootUrl);
  }
  
  // Prepend rootUrl if it's a relative path
  if (!url.startsWith('http')) {
    return '${AppConfig.rootUrl}${url.startsWith('/') ? '' : '/'}$url';
  }
  
  return url;
}

class Book {
  final String id;
  final String title;
  final String author;
  final String genre;
  final String description;
  final String coverImage;
  final double price;
  final double finalPrice;
  final int discountPercent;
  final int stock;
  final double avgRating;
  final int ratingsCount;
  final bool isBestseller;
  final DateTime? publishedDate;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.genre,
    required this.description,
    required this.coverImage,
    required this.price,
    required this.finalPrice,
    required this.discountPercent,
    required this.stock,
    required this.avgRating,
    required this.ratingsCount,
    required this.isBestseller,
    this.publishedDate,
  });

  bool get hasDiscount => discountPercent > 0;
  bool get inStock => stock > 0;

  factory Book.fromJson(Map<String, dynamic> j) => Book(
        id: '${j['id'] ?? j['_id']}',
        title: j['title'] ?? '',
        author: j['author'] ?? '',
        genre: j['genre'] ?? '',
        description: j['description'] ?? '',
        coverImage: _fixUrl(j['coverImage']),
        price: _d(j['price']),
        finalPrice: j['finalPrice'] != null ? _d(j['finalPrice']) : _d(j['price']),
        discountPercent: _i(j['discountPercent']),
        stock: _i(j['stock']),
        avgRating: _d(j['avgRating']),
        ratingsCount: _i(j['ratingsCount']),
        isBestseller: j['isBestseller'] == true,
        publishedDate: j['publishedDate'] != null ? DateTime.tryParse('${j['publishedDate']}') : null,
      );

  static List<Book> list(dynamic l) =>
      (l as List? ?? []).map((e) => Book.fromJson(Map<String, dynamic>.from(e))).toList();
}

class CategoryModel {
  final String id;
  final String name;
  final String icon;
  final String color;
  CategoryModel({required this.id, required this.name, required this.icon, required this.color});

  factory CategoryModel.fromJson(Map<String, dynamic> j) => CategoryModel(
        id: '${j['id'] ?? j['_id']}',
        name: j['name'] ?? '',
        icon: j['icon'] ?? 'book',
        color: j['color'] ?? '#1E88E5',
      );
}

class BannerModel {
  final String id;
  final String title;
  final String subtitle;
  final String image;
  final String buttonText;
  final String genre;
  BannerModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.image,
    required this.buttonText,
    required this.genre,
  });

  factory BannerModel.fromJson(Map<String, dynamic> j) => BannerModel(
        id: '${j['id'] ?? j['_id']}',
        title: j['title'] ?? '',
        subtitle: j['subtitle'] ?? '',
        image: _fixUrl(j['image']),
        buttonText: j['buttonText'] ?? 'Shop Now',
        genre: j['genre'] ?? '',
      );
}

class ReviewModel {
  final String id;
  final String userId;
  final String userName;
  final int rating;
  final String comment;
  final int likesCount;
  final bool likedByMe;
  final DateTime? createdAt;

  ReviewModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.likesCount,
    required this.likedByMe,
    this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> j) => ReviewModel(
        id: '${j['id']}',
        userId: '${j['user']}',
        userName: j['userName'] ?? 'User',
        rating: _i(j['rating']),
        comment: j['comment'] ?? '',
        likesCount: _i(j['likesCount']),
        likedByMe: j['likedByMe'] == true,
        createdAt: j['createdAt'] != null ? DateTime.tryParse('${j['createdAt']}') : null,
      );
}
