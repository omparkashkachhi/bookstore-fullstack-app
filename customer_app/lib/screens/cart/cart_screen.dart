import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../bottom_navigation/main_navigation.dart';
import '../../components/app_network_image.dart';
import '../../components/custom_button.dart';
import '../../components/quantity_stepper.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/state_views.dart';
import '../../models/cart_model.dart';
import '../../providers/cart_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final pad = Responsive.pad(context);

    Widget body;
    if (cart.loading && cart.cart.items.isEmpty) {
      body = const LoadingView();
    } else if (cart.error != null && cart.cart.items.isEmpty) {
      body = ErrorView(message: cart.error!, onRetry: cart.load);
    } else if (cart.cart.items.isEmpty) {
      body = EmptyView(
        icon: Icons.shopping_cart_outlined,
        title: AppStrings.emptyCart,
        subtitle: 'Add some books to get started',
        buttonText: 'Browse Books',
        onPressed: () => mainTab.value = 0,
      );
    } else {
      body = Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: cart.load,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(pad, 12, pad, 16),
                itemCount: cart.cart.items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => _CartTile(item: cart.cart.items[i]),
              ),
            ),
          ),
          // Modern & Clean Checkout Bottom Container
          Container(
            padding: EdgeInsets.fromLTRB(pad, 16, pad, 16),
            decoration: BoxDecoration(
              color: context.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
              border: Border(top: BorderSide(color: context.border.withOpacity(0.5))),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Amount (${cart.count} items)',
                        style: TextStyle(
                          color: context.muted,
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        money(cart.cart.totalAmount),
                        style: TextStyle(
                          color: context.primary,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  CustomButton(
                    text: AppStrings.checkout,
                    icon: Icons.arrow_forward_rounded,
                    trailingIcon: true,
                    color: AppColors.primaryLight,
                    onPressed: () => Navigator.pushNamed(context, Routes.checkout),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('My Cart', style: TextStyle(fontWeight: FontWeight.w700)),
        elevation: 0,
        actions: [
          if (cart.cart.items.isNotEmpty)
            IconButton(
              tooltip: 'Clear cart',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                if (await confirmDialog(context, 'Clear cart', 'Remove all items from your cart?', confirm: 'Clear')) {
                  final err = await cart.clear();
                  if (err != null && context.mounted) showSnack(context, err, error: true);
                }
              },
            ),
        ],
      ),
      body: ResponsiveCenter(maxWidth: 800, child: body),
    );
  }
}

class _CartTile extends StatelessWidget {
  final CartItem item;
  const _CartTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    final book = item.book;
    final textColor = Theme.of(context).colorScheme.onSurface;

    Future<void> run(Future<String?> f) async {
      final err = await f;
      if (err != null && context.mounted) showSnack(context, err, error: true);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.border.withOpacity(0.6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Book Cover Image
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, Routes.bookDetails, arguments: book.id),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 68,
                height: 96,
                child: AppNetworkImage(url: book.coverImage, radius: 10, fallbackText: book.title),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Book Details & Quantity Stepper
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: textColor,
                          height: 1.2,
                        ),
                      ),
                    ),
                    // Delete Button
                    InkWell(
                      onTap: () => run(cart.remove(book.id)),
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Icon(Icons.close_rounded, size: 18, color: context.muted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  book.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.muted, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      money(book.finalPrice),
                      style: TextStyle(
                        color: context.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      money(item.lineTotal),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    QuantityStepper(
                      value: item.quantity,
                      max: book.stock,
                      onChanged: (q) => run(cart.setQuantity(book.id, q)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}