import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/routes.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/context_ext.dart';
import '../core/utils/helpers.dart';
import '../models/book_model.dart';
import '../providers/wishlist_provider.dart';
import 'app_network_image.dart';
import 'rating_stars.dart';

/// Vertical book card. Works inside a grid (fills its cell) or a horizontal
/// list (wrap it in a SizedBox with a width/height).
class BookCard extends StatelessWidget {
  final Book book;
  const BookCard({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, Routes.bookDetails, arguments: book.id),
      child: Container(
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppNetworkImage(url: book.coverImage, fallbackText: book.title),
                  if (book.hasDiscount)
                    Positioned(
                      left: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(10)),
                        child: Text('${book.discountPercent}% OFF',
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.black87)),
                      ),
                    ),
                  Positioned(right: 4, top: 4, child: WishlistButton(book: book, small: true)),
                  if (!book.inStock)
                    Positioned.fill(
                      child: Container(
                        color: Colors.black54,
                        alignment: Alignment.center,
                        child: const Text('Out of stock', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  Text(book.author, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: context.muted, fontSize: 11)),
                  const SizedBox(height: 4),
                  Row(children: [
                    RatingStars(rating: book.avgRating, size: 12),
                    const SizedBox(width: 4),
                    Text(book.avgRating.toStringAsFixed(1), style: TextStyle(color: context.muted, fontSize: 11)),
                  ]),
                  const SizedBox(height: 4),
                  Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, children: [
                    Text(money(book.finalPrice), style: TextStyle(color: context.primary, fontWeight: FontWeight.w700, fontSize: 15)),
                    if (book.hasDiscount)
                      Text(money(book.price),
                          style: TextStyle(color: context.muted, fontSize: 11, decoration: TextDecoration.lineThrough)),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Heart button connected to the wishlist provider.
class WishlistButton extends StatelessWidget {
  final Book book;
  final bool small;
  const WishlistButton({super.key, required this.book, this.small = false});

  @override
  Widget build(BuildContext context) {
    final wished = context.select<WishlistProvider, bool>((w) => w.isWished(book.id));
    return IconButton(
      visualDensity: small ? VisualDensity.compact : null,
      style: IconButton.styleFrom(backgroundColor: small ? Colors.white.withOpacity(0.85) : null),
      icon: Icon(
        wished ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        size: small ? 18 : 26,
        color: wished ? AppColors.danger : (small ? Colors.black54 : null),
      ),
      onPressed: () async {
        final err = await context.read<WishlistProvider>().toggle(book);
        if (!context.mounted) return;
        if (err != null) {
          showSnack(context, err, error: true);
        } else {
          showSnack(context, wished ? 'Removed from wishlist' : 'Added to wishlist');
        }
      },
    );
  }
}

/// Horizontal scrolling list of books (Home sections, related books...).
class BookHorizontalList extends StatelessWidget {
  final List<Book> books;
  final double height;
  const BookHorizontalList({super.key, required this.books, this.height = 290});

  @override
  Widget build(BuildContext context) {
    final w = bookCardWidth(context);
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: books.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) => SizedBox(width: w, child: BookCard(book: books[i])),
      ),
    );
  }
}

// Card width: ~42% of screen on phones, fixed on bigger screens.
double bookCardWidth(BuildContext c) {
  final w = MediaQuery.sizeOf(c).width;
  return w < 600 ? (w * 0.42).clamp(140.0, 190.0).toDouble() : 190;
}
