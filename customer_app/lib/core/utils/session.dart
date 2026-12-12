import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/book_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/wishlist_provider.dart';

/// Clears the user session and every per-user cache, then opens Login.
Future<void> performLogout(BuildContext context) async {
  final nav = Navigator.of(context);
  await context.read<AuthProvider>().logout();
  context.read<CartProvider>().reset();
  context.read<WishlistProvider>().reset();
  context.read<OrderProvider>().reset();
  context.read<BookProvider>().reset();
  nav.pushNamedAndRemoveUntil(Routes.login, (r) => false);
}
