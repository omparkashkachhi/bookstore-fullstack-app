import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../bottom_navigation/main_navigation.dart';
import '../../components/app_network_image.dart';
import '../../components/book_card.dart';
import '../../components/section_header.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/state_views.dart';
import '../../models/book_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/book_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/theme_provider.dart';
import '../books/book_search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final books = context.watch<BookProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final name = context.select<AuthProvider, String>((a) => a.user?.name ?? '');
    final cartCount = context.select<CartProvider, int>((c) => c.count);
    final pad = Responsive.pad(context);
    final isDark = themeProvider.mode == ThemeMode.dark;

    Widget body;
    if (books.loading && !books.loaded) {
      body = const LoadingView();
    } else if (books.error != null && !books.loaded) {
      body = ErrorView(message: books.error!, onRetry: () => books.loadHome(force: true));
    } else {
      body = RefreshIndicator(
        onRefresh: () => books.loadHome(force: true),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(pad, 0, pad, 24),
          child: ResponsiveCenter(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const _SearchBar(),
              const SizedBox(height: 16),
              if (books.banners.isNotEmpty) _BannerCarousel(banners: books.banners),
              if (books.categories.isNotEmpty) ...[
                const SectionHeader(title: AppStrings.topCategories),
                _Categories(categories: books.categories),
              ],
              if (books.bestsellers.isNotEmpty) ...[
                SectionHeader(
                  title: AppStrings.bestSellers,
                  onSeeAll: () => Navigator.pushNamed(context, Routes.bookList,
                      arguments: const BookListArgs(title: AppStrings.bestSellers, bestseller: true, sort: 'popular')),
                ),
                BookHorizontalList(books: books.bestsellers),
              ],
              if (books.newArrivals.isNotEmpty) ...[
                SectionHeader(
                  title: AppStrings.newArrivals,
                  onSeeAll: () => Navigator.pushNamed(context, Routes.bookList,
                      arguments: const BookListArgs(title: AppStrings.newArrivals, sort: 'newest')),
                ),
                BookHorizontalList(books: books.newArrivals),
              ],
              if (books.bestsellers.isEmpty && books.newArrivals.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 60),
                  child: EmptyView(icon: Icons.menu_book_rounded, title: 'No books yet', subtitle: 'Check back soon!'),
                ),
            ]),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: false,
        toolbarHeight: 70,
        titleSpacing: pad,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            'Hello, ${name.isNotEmpty ? name.split(' ').first : 'Guest'} 👋',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          Text(
            'Find your favorite books...',
            style: TextStyle(fontSize: 12, color: context.muted, fontWeight: FontWeight.w400),
          ),
        ]),
        actions: [
          IconButton(
            onPressed: () => themeProvider.setMode(isDark ? ThemeMode.light : ThemeMode.dark),
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              size: 24,
            ),
          ),
          Padding(
            padding: EdgeInsets.only(right: pad - 8),
            child: IconButton(
              onPressed: () => mainTab.value = 2,
              icon: Badge(
                isLabelVisible: cartCount > 0,
                label: Text('$cartCount'),
                child: const Icon(Icons.shopping_cart_outlined, size: 26),
              ),
            ),
          ),
        ],
      ),
      body: body,
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => Navigator.pushNamed(context, Routes.bookList, arguments: const BookListArgs(autofocus: true)),
    child: Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.border),
      ),
      child: Row(children: [
        Icon(Icons.search_rounded, color: context.muted),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            AppStrings.search,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: context.muted, fontSize: 14),
          ),
        ),
        Icon(Icons.tune_rounded, color: context.primary),
      ]),
    ),
  );
}

class _BannerCarousel extends StatefulWidget {
  final List<BannerModel> banners;
  const _BannerCarousel({required this.banners});
  @override
  State<_BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<_BannerCarousel> {
  final _controller = PageController(viewportFraction: 0.94);
  Timer? _timer;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_controller.hasClients || widget.banners.length < 2) return;
      final next = (_page + 1) % widget.banners.length;
      _controller.animateToPage(next, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = Responsive.value<double>(context, mobile: 175, tablet: 200, desktop: 230);
    return Column(children: [
      SizedBox(
        height: h,
        child: PageView.builder(
          controller: _controller,
          itemCount: widget.banners.length,
          onPageChanged: (i) => setState(() => _page = i),
          itemBuilder: (_, i) {
            final b = widget.banners[i];
            return GestureDetector(
              onTap: () => Navigator.pushNamed(context, Routes.bookList,
                  arguments: BookListArgs(title: b.title, genre: b.genre.isEmpty ? null : b.genre, sort: 'popular')),
              child: Container(
                margin: const EdgeInsets.only(right: 10),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  gradient: AppColors.bannerGradient,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(fit: StackFit.expand, children: [
                  // Background Banner Image or Gradient Overlay
                  if (b.image.isNotEmpty) AppNetworkImage(url: b.image),
                  if (b.image.isNotEmpty) Container(color: Colors.black.withOpacity(0.45)),

                  // Decorative Floating Book / Sale Artwork on Right side
                  Positioned(
                    right: 16,
                    bottom: 16,
                    top: 16,
                    child: Container(
                      width: 95,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white.withOpacity(0.2)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.menu_book_rounded, size: 38, color: Colors.white),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'HOT SALE',
                              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.black87),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Banner Text Content
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 125, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          b.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          b.subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.2),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(20)),
                          child: Text(
                            '${b.buttonText}  →',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: Colors.black87),
                          ),
                        ),
                      ],
                    ),
                  ),
                ]),
              ),
            );
          },
        ),
      ),
      if (widget.banners.length > 1) ...[
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (int i = 0; i < widget.banners.length; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == _page ? 20 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: i == _page ? context.primary : context.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ]),
      ],
    ]);
  }
}

class _Categories extends StatelessWidget {
  final List<CategoryModel> categories;
  const _Categories({required this.categories});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (_, i) {
          final c = categories[i];
          final color = hexColor(c.color);
          return GestureDetector(
            onTap: () => Navigator.pushNamed(context, Routes.bookList, arguments: BookListArgs(title: c.name, genre: c.name)),
            child: SizedBox(
              width: 72,
              child: Column(children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(categoryIcon(c.icon), color: color, size: 30),
                ),
                const SizedBox(height: 6),
                Text(
                  c.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ]),
            ),
          );
        },
      ),
    );
  }
}