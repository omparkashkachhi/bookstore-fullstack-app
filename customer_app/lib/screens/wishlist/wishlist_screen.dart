import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../bottom_navigation/main_navigation.dart';
import '../../components/app_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/state_views.dart';
import '../../models/book_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final w = context.watch<WishlistProvider>();
    final pad = Responsive.pad(context);

    Widget body;
    if (w.loading && w.books.isEmpty) {
      body = const LoadingView();
    } else if (w.error != null && w.books.isEmpty) {
      body = ErrorView(message: w.error!, onRetry: w.load);
    } else if (w.books.isEmpty) {
      body = EmptyView(
        icon: Icons.favorite_border_rounded,
        title: AppStrings.emptyWishlist,
        subtitle: 'Tap the heart on any book to save it here',
        buttonText: 'Explore Books',
        onPressed: () => mainTab.value = 0,
      );
    } else {
      body = RefreshIndicator(
        onRefresh: w.load,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(pad, 8, pad, 16),
          itemCount: w.books.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) => _WishTile(book: w.books[i]),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('My Wishlist'),
        actions: [
          if (w.books.isNotEmpty)
            IconButton(
              tooltip: 'Clear wishlist',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                if (await confirmDialog(context, 'Clear wishlist', 'Remove all saved books?', confirm: 'Clear')) {
                  w.clear();
                }
              },
            ),
        ],
      ),
      body: ResponsiveCenter(maxWidth: 800, child: body),
    );
  }
}

class _WishTile extends StatelessWidget {
  final Book book;
  const _WishTile({required this.book});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, Routes.bookDetails, arguments: book.id),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.border),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 62,
              height: 88,
              child: AppNetworkImage(url: book.coverImage, radius: 10, fallbackText: book.title),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    book.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    money(book.finalPrice),
                    style: TextStyle(
                      color: context.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.favorite_rounded, color: AppColors.danger),
                  onPressed: () => context.read<WishlistProvider>().toggle(book),
                ),
                IconButton(
                  icon: Icon(Icons.add_shopping_cart_rounded, color: context.primary),
                  onPressed: book.inStock
                      ? () async {
                    final err = await context.read<CartProvider>().add(book.id);
                    if (context.mounted) showSnack(context, err ?? 'Added to cart', error: err != null);
                  }
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}