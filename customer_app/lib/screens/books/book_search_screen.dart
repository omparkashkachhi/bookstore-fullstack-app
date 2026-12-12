import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_config.dart';
import '../../components/book_card.dart';
import '../../core/network/api_service.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/state_views.dart';
import '../../models/book_model.dart';
import '../../providers/book_provider.dart';
import '../../services/book_service.dart';

/// Arguments for the list/search screen (category, bestsellers, new arrivals, search).
class BookListArgs {
  final String? title;
  final String? query;
  final String? genre;
  final String? sort;
  final bool bestseller;
  final bool autofocus;
  const BookListArgs({
    this.title,
    this.query,
    this.genre,
    this.sort,
    this.bestseller = false,
    this.autofocus = false,
  });
}

const _sortLabels = {
  'popular': 'Popularity',
  'newest': 'Release date',
  'price_asc': 'Price: Low to High',
  'price_desc': 'Price: High to Low',
  'rating': 'Top rated',
};

// Pakistani Rupees ke mutabiq max price range
const double _maxPrice = 10000;

class BookSearchScreen extends StatefulWidget {
  final BookListArgs args;
  const BookSearchScreen({super.key, required this.args});

  @override
  State<BookSearchScreen> createState() => _BookSearchScreenState();
}

class _BookSearchScreenState extends State<BookSearchScreen> {
  final _service = BookService();
  final _search = TextEditingController();
  final _scroll = ScrollController();
  Timer? _debounce;
  Timer? _liveTimer;

  List<Book> _books = [];
  int _page = 1;
  int _pages = 1;
  int _total = 0;
  bool _loading = true;
  bool _syncing = false;
  bool _loadingMore = false;
  bool _isFilterSheetOpen = false;
  String? _error;

  String? _genre;
  String? _sort;
  RangeValues _price = const RangeValues(0, _maxPrice);

  @override
  void initState() {
    super.initState();
    _search.text = widget.args.query ?? '';
    _genre = widget.args.genre;
    _sort = widget.args.sort;

    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) {
        _loadMore();
      }
    });

    _fetch();

    // Real-time auto-sync har 15 seconds baad
    _liveTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!mounted || _loading || _syncing || _loadingMore || _isFilterSheetOpen) {
        return;
      }
      _fetch(silent: true);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _liveTimer?.cancel();
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool get _priceActive => _price.start > 0 || _price.end < _maxPrice;
  int get _activeFilters =>
      (_genre != null ? 1 : 0) + (_sort != null ? 1 : 0) + (_priceActive ? 1 : 0);

  Future<BookPage> _request(int page) => _service.search(
    q: _search.text.trim(),
    genre: _genre,
    sort: _sort,
    minPrice: _price.start > 0 ? _price.start : null,
    maxPrice: _price.end < _maxPrice ? _price.end : null,
    bestseller: widget.args.bestseller,
    page: page,
  );

  Future<void> _fetch({bool silent = false}) async {
    if (!mounted) return;
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    } else {
      setState(() => _syncing = true);
    }

    try {
      final r = await _request(1);
      if (!mounted) return;
      setState(() {
        _books = r.books;
        _page = r.page;
        _pages = r.pages;
        _total = r.total;
        _loading = false;
        _syncing = false;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        if (!silent) _error = e.message;
        _loading = false;
        _syncing = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        if (!silent) _error = 'Failed to load books.';
        _loading = false;
        _syncing = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loading || _syncing || _loadingMore || _page >= _pages) return;
    setState(() => _loadingMore = true);
    try {
      final r = await _request(_page + 1);
      if (!mounted) return;
      setState(() {
        _books = [..._books, ...r.books];
        _page = r.page;
        _pages = r.pages;
      });
    } on ApiException {
      // ignore - user can scroll again to retry
    }
    if (mounted) setState(() => _loadingMore = false);
  }

  void _onChanged(String _) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => _fetch());
  }

  Future<void> _openFilters() async {
    final categories =
    context.read<BookProvider>().categories.map((c) => c.name).toList();
    String? genre = _genre;
    String? sort = _sort;
    RangeValues price = _price;
    final textColor = Theme.of(context).colorScheme.onSurface;
    const currency = AppConfig.currency;

    setState(() => _isFilterSheetOpen = true);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              14,
              20,
              20 + MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: context.muted.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Filters & Sort',
                        style: ctx.tt.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                      TextButton(
                        onPressed: () => setSheet(() {
                          genre = null;
                          sort = null;
                          price = const RangeValues(0, _maxPrice);
                        }),
                        child: Text(
                          'Reset',
                          style: TextStyle(
                            color: context.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sort by',
                    style: TextStyle(fontWeight: FontWeight.w600, color: textColor),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final e in _sortLabels.entries)
                        ChoiceChip(
                          label: Text(e.value),
                          selected: sort == e.key,
                          showCheckmark: false,
                          backgroundColor: context.surface,
                          selectedColor: context.primary,
                          labelStyle: TextStyle(
                            color: sort == e.key ? Colors.white : textColor,
                            fontSize: 13,
                            fontWeight:
                            sort == e.key ? FontWeight.w600 : FontWeight.normal,
                          ),
                          onSelected: (s) => setSheet(() => sort = s ? e.key : null),
                        ),
                    ],
                  ),
                  if (categories.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      'Genre',
                      style: TextStyle(fontWeight: FontWeight.w600, color: textColor),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in categories)
                          ChoiceChip(
                            label: Text(c),
                            selected: genre == c,
                            showCheckmark: false,
                            backgroundColor: context.surface,
                            selectedColor: context.primary,
                            labelStyle: TextStyle(
                              color: genre == c ? Colors.white : textColor,
                              fontSize: 13,
                              fontWeight:
                              genre == c ? FontWeight.w600 : FontWeight.normal,
                            ),
                            onSelected: (s) => setSheet(() => genre = s ? c : null),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Price Range',
                        style: TextStyle(fontWeight: FontWeight.w600, color: textColor),
                      ),
                      Text(
                        '$currency${price.start.round()} - $currency${price.end.round()}${price.end >= _maxPrice ? '+' : ''}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: context.primary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  RangeSlider(
                    values: price,
                    min: 0,
                    max: _maxPrice,
                    divisions: 20,
                    activeColor: context.primary,
                    labels: RangeLabels(
                      '$currency${price.start.round()}',
                      '$currency${price.end.round()}${price.end >= _maxPrice ? '+' : ''}',
                    ),
                    onChanged: (v) => setSheet(() => price = v),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        setState(() {
                          _genre = genre;
                          _sort = sort;
                          _price = price;
                        });
                        _fetch();
                      },
                      child: const Text(
                        'Apply Filters',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (mounted) {
      setState(() => _isFilterSheetOpen = false);
    }
  }

  Widget _buildActiveFilterChips() {
    final chips = <Widget>[];
    if (_genre != null) {
      chips.add(
        InputChip(
          label: Text('Genre: $_genre'),
          onDeleted: () {
            setState(() => _genre = null);
            _fetch();
          },
        ),
      );
    }
    if (_sort != null) {
      chips.add(
        InputChip(
          label: Text(_sortLabels[_sort] ?? _sort!),
          onDeleted: () {
            setState(() => _sort = null);
            _fetch();
          },
        ),
      );
    }
    if (_priceActive) {
      chips.add(
        InputChip(
          label: Text(
            '${AppConfig.currency}${_price.start.round()} - ${AppConfig.currency}${_price.end.round()}',
          ),
          onDeleted: () {
            setState(() => _price = const RangeValues(0, _maxPrice));
            _fetch();
          },
        ),
      );
    }
    if (chips.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: chips,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pad = Responsive.pad(context);
    final title = widget.args.title ?? 'Search';
    final screenWidth = MediaQuery.sizeOf(context).width;

    final double barHeight = screenWidth < 360 ? 48 : 52;
    final double filterBtnSize = barHeight;
    final double gridSpacing = screenWidth >= 768 ? 18 : 14;
    final double maxExtent = screenWidth >= 900
        ? 240
        : screenWidth >= 600
        ? 220
        : 200;
    final double aspectRatio = screenWidth < 360
        ? 0.48
        : screenWidth >= 768
        ? 0.58
        : 0.54;

    Widget content;
    if (_loading) {
      content = const LoadingView();
    } else if (_error != null) {
      content = RefreshIndicator(
        onRefresh: () => _fetch(),
        child: ListView(
          children: [
            SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.6,
              child: ErrorView(message: _error!, onRetry: _fetch),
            ),
          ],
        ),
      );
    } else if (_books.isEmpty) {
      content = RefreshIndicator(
        onRefresh: () => _fetch(),
        child: ListView(
          children: [
            SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.6,
              child: const EmptyView(
                icon: Icons.search_off_rounded,
                title: 'No books found',
                subtitle: 'Try a different keyword or filter',
              ),
            ),
          ],
        ),
      );
    } else {
      content = RefreshIndicator(
        onRefresh: () => _fetch(),
        child: CustomScrollView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(pad, 4, pad, 10),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$_total book${_total == 1 ? '' : 's'} found',
                      style: TextStyle(color: context.muted, fontSize: 13),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          margin: const EdgeInsets.only(right: 6),
                          decoration: const BoxDecoration(
                            color: Color(0xFF22C55E),
                            shape: BoxShape.circle,
                          ),
                        ),
                        Text(
                          _syncing ? 'Syncing...' : 'Live',
                          style: const TextStyle(
                            color: Color(0xFF16A34A),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(pad, 0, pad, 16),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: maxExtent,
                  mainAxisSpacing: gridSpacing,
                  crossAxisSpacing: gridSpacing,
                  childAspectRatio: aspectRatio,
                ),
                delegate: SliverChildBuilderDelegate(
                      (_, i) => BookCard(book: _books[i]),
                  childCount: _books.length,
                ),
              ),
            ),
            if (_loadingMore)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: 'Sync now',
            onPressed: _syncing ? null : () => _fetch(silent: true),
            icon: _syncing
                ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ResponsiveCenter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(pad, 8, pad, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: barHeight,
                          child: TextField(
                            controller: _search,
                            autofocus: widget.args.autofocus,
                            textInputAction: TextInputAction.search,
                            onChanged: _onChanged,
                            onSubmitted: (_) => _fetch(),
                            decoration: InputDecoration(
                              hintText: 'Search by title, author or genre',
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 0,
                              ),
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _search.text.isEmpty
                                  ? null
                                  : IconButton(
                                icon: const Icon(Icons.close_rounded, size: 20),
                                onPressed: () {
                                  _search.clear();
                                  _fetch();
                                  setState(() {});
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Badge(
                        isLabelVisible: _activeFilters > 0,
                        label: Text(
                          '$_activeFilters',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        offset: const Offset(-2, 2),
                        child: Material(
                          color: context.primary,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            onTap: _openFilters,
                            borderRadius: BorderRadius.circular(14),
                            child: SizedBox(
                              width: filterBtnSize,
                              height: filterBtnSize,
                              child: const Center(
                                child: Icon(
                                  Icons.tune_rounded,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  _buildActiveFilterChips(),
                ],
              ),
            ),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }
}