import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../bottom_navigation/main_navigation.dart';
import '../../components/app_network_image.dart';
import '../../components/book_card.dart';
import '../../components/custom_button.dart';
import '../../components/quantity_stepper.dart';
import '../../components/rating_stars.dart';
import '../../components/section_header.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/api_service.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/state_views.dart';
import '../../models/book_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../services/book_service.dart';

class BookDetailsScreen extends StatefulWidget {
  final String bookId;
  const BookDetailsScreen({super.key, required this.bookId});

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  final _service = BookService();
  Book? _book;
  List<Book> _related = [];
  List<ReviewModel> _reviews = [];
  bool _loading = true;
  String? _error;
  int _qty = 1;
  bool _adding = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final d = await _service.details(widget.bookId);
      List<ReviewModel> r = [];
      try {
        r = await _service.reviews(widget.bookId);
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _book = d.book;
        _related = d.related;
        _reviews = r;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Error loading book: $e';
        _loading = false;
      });
    }
  }

  Future<void> _reloadReviews() async {
    try {
      final d = await _service.details(widget.bookId);
      final r = await _service.reviews(widget.bookId);
      if (!mounted) return;
      setState(() {
        _book = d.book;
        _reviews = r;
      });
    } on ApiException {
      /* ignore */
    }
  }

  Future<void> _addToCart() async {
    if (_book == null) return;
    setState(() => _adding = true);
    final err = await context.read<CartProvider>().add(_book!.id, _qty);
    if (!mounted) return;
    setState(() => _adding = false);
    if (err != null) {
      showSnack(context, err, error: true);
    } else {
      showSnack(context, '${_book!.title} added to cart');
    }
  }

  Future<void> _toggleLike(ReviewModel r) async {
    try {
      final updated = await _service.toggleLike(r.id);
      if (!mounted) return;
      setState(
            () => _reviews = _reviews.map((e) => e.id == r.id ? updated : e).toList(),
      );
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  void _writeReview() {
    int rating = 5;
    final comment = TextEditingController();
    bool sending = false;
    final textColor = Theme.of(context).colorScheme.onSurface;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Rate this book',
                style: ctx.tt.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 12),
              RatingStars(
                rating: rating.toDouble(),
                size: 38,
                onChanged: (v) => setSheet(() => rating = v),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: comment,
                maxLines: 4,
                maxLength: 500,
                decoration: const InputDecoration(
                  hintText: 'Share your thoughts (optional)',
                ),
              ),
              const SizedBox(height: 8),
              CustomButton(
                text: 'Submit Review',
                loading: sending,
                onPressed: () async {
                  setSheet(() => sending = true);
                  try {
                    await _service.addReview(
                      widget.bookId,
                      rating,
                      comment.text.trim(),
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) showSnack(context, 'Thanks for your review!');
                    _reloadReviews();
                  } on ApiException catch (e) {
                    setSheet(() => sending = false);
                    if (mounted) showSnack(context, e.message, error: true);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Book Details')),
        body: const LoadingView(),
      );
    }
    if (_error != null || _book == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Book Details')),
        body: ErrorView(
          message: _error ?? 'Book not found',
          onRetry: _load,
        ),
      );
    }

    final book = _book!;
    final pad = Responsive.pad(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final wide = screenWidth >= 700;
    final textColor = Theme.of(context).colorScheme.onSurface;

    final double coverWidth = wide ? 210 : (screenWidth < 360 ? 150 : 175);
    final double coverHeight = wide ? 300 : (screenWidth < 360 ? 220 : 255);

    final coverBox = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            context.primary.withValues(alpha: 0.22),
            context.primary.withValues(alpha: 0.05),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.border.withValues(alpha: 0.6)),
      ),
      child: Center(
        child: SizedBox(
          width: coverWidth,
          height: coverHeight,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: AppNetworkImage(
              url: book.coverImage,
              radius: 16,
              fallbackText: book.title,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );

    final info = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Text(
          book.title,
          textAlign: wide ? TextAlign.start : TextAlign.center,
          style: context.tt.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: textColor,
            fontSize: screenWidth < 360 ? 20 : 23,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          book.author,
          textAlign: wide ? TextAlign.start : TextAlign.center,
          style: TextStyle(
            color: context.muted,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        Chip(
          label: Text(
            book.genre,
            style: TextStyle(color: textColor, fontWeight: FontWeight.w600, fontSize: 12),
          ),
          visualDensity: VisualDensity.compact,
          backgroundColor: context.surface,
          side: BorderSide(color: context.border),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            RatingStars(rating: book.avgRating, size: 18),
            const SizedBox(width: 6),
            Text(
              '${book.avgRating.toStringAsFixed(1)} (${book.ratingsCount} reviews)',
              style: TextStyle(color: context.muted, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: wide ? WrapAlignment.start : WrapAlignment.center,
          spacing: 10,
          runSpacing: 6,
          children: [
            Text(
              money(book.finalPrice),
              style: TextStyle(
                color: context.primary,
                fontSize: screenWidth < 360 ? 24 : 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (book.hasDiscount) ...[
              Text(
                money(book.price),
                style: TextStyle(
                  color: context.muted,
                  decoration: TextDecoration.lineThrough,
                  fontSize: 15,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${book.discountPercent}% OFF',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: AppColors.warning,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: (book.inStock ? AppColors.success : AppColors.danger).withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            book.inStock ? 'In stock (${book.stock} left)' : 'Out of stock',
            style: TextStyle(
              color: book.inStock ? AppColors.success : AppColors.danger,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Details'),
        actions: [
          Center(child: WishlistButton(book: book)),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(pad, 10, pad, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 280, child: coverBox),
                  const SizedBox(width: 28),
                  Expanded(child: info),
                ],
              )
            else ...[
              coverBox,
              const SizedBox(height: 20),
              SizedBox(width: double.infinity, child: info),
            ],
            const SizedBox(height: 24),
            Text(
              'About this book',
              style: context.tt.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: context.border),
              ),
              child: Text(
                book.description.isEmpty
                    ? 'No description available.'
                    : book.description,
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.85),
                  height: 1.6,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 22),
            SectionHeader(title: 'Reviews (${_reviews.length})'),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _writeReview,
              icon: const Icon(Icons.rate_review_outlined),
              label: const Text('Write a review'),
            ),
            const SizedBox(height: 12),
            if (_reviews.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'No reviews yet. Be the first!',
                  style: TextStyle(color: context.muted),
                ),
              )
            else
              for (final r in _reviews)
                _ReviewTile(
                  review: r,
                  onLike: () => _toggleLike(r),
                  mine: r.userId == context.read<AuthProvider>().user?.id,
                ),
            if (_related.isNotEmpty) ...[
              const SizedBox(height: 16),
              const SectionHeader(title: 'You may also like'),
              const SizedBox(height: 10),
              // Explicit height so horizontal ListView never causes unbounded height crash
              SizedBox(
                height: 295,
                child: BookHorizontalList(books: _related),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 76,
          padding: EdgeInsets.symmetric(horizontal: pad, vertical: 10),
          decoration: BoxDecoration(
            color: context.surface,
            border: Border(top: BorderSide(color: context.border)),
          ),
          child: Row(
            children: [
              QuantityStepper(
                value: _qty,
                max: book.stock < 1 ? 1 : book.stock,
                onChanged: (v) => setState(() => _qty = v),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomButton(
                  text: book.inStock ? 'Add to Cart' : 'Out of stock',
                  icon: Icons.shopping_cart_outlined,
                  loading: _adding,
                  onPressed: book.inStock ? _addToCart : null,
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Go to cart',
                onPressed: () {
                  mainTab.value = 2;
                  Navigator.popUntil(
                    context,
                        (r) => r.settings.name == Routes.main || r.isFirst,
                  );
                },
                icon: const Icon(Icons.arrow_forward_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final ReviewModel review;
  final VoidCallback onLike;
  final bool mine;
  const _ReviewTile({
    required this.review,
    required this.onLike,
    required this.mine,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: context.primary,
                child: Text(
                  review.userName.isEmpty
                      ? '?'
                      : review.userName[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mine ? '${review.userName} (You)' : review.userName,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                    Text(
                      formatDate(review.createdAt),
                      style: TextStyle(color: context.muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              RatingStars(rating: review.rating.toDouble(), size: 15),
            ],
          ),
          if (review.comment.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              review.comment,
              style: TextStyle(height: 1.4, color: textColor),
            ),
          ],
          const SizedBox(height: 6),
          InkWell(
            onTap: onLike,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    review.likedByMe
                        ? Icons.thumb_up_alt_rounded
                        : Icons.thumb_up_alt_outlined,
                    size: 18,
                    color: review.likedByMe ? context.primary : context.muted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${review.likesCount}',
                    style: TextStyle(color: context.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}