import 'package:flutter/material.dart';

import '../bottom_navigation/main_navigation.dart';
import '../screens/admin/admin_panel_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/books/book_details_screen.dart';
import '../screens/books/book_search_screen.dart';
import '../screens/cart/cart_screen.dart';
import '../screens/cart/checkout_screen.dart';
import '../screens/orders/order_details_screen.dart';
import '../screens/orders/orders_screen.dart';
import '../screens/profile/addresses_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/profile/payment_methods_screen.dart';
import '../screens/profile/settings_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/wishlist/wishlist_screen.dart';

class Routes {
  static const splash = '/';
  static const login = '/login';
  static const signup = '/signup';
  static const forgot = '/forgot-password';
  static const main = '/main';
  static const bookDetails = '/book';
  static const bookList = '/books';
  static const cart = '/cart';
  static const wishlist = '/wishlist';
  static const orders = '/orders';
  static const checkout = '/checkout';
  static const orderDetails = '/order';
  static const editProfile = '/edit-profile';
  static const addresses = '/addresses';
  static const payments = '/payments';
  static const settings = '/settings';
  static const admin = '/admin';

  static Route<dynamic> generate(RouteSettings s) {
    Widget page;
    switch (s.name) {
      case splash:
        page = const SplashScreen();
        break;
      case login:
        page = const LoginScreen();
        break;
      case signup:
        page = const SignupScreen();
        break;
      case forgot:
        page = const ForgotPasswordScreen();
        break;
      case main:
        page = const MainNavigation();
        break;
      case bookDetails:
        // Adjust this if you passed the whole Book object or just ID
        page = BookDetailsScreen(bookId: s.arguments as String);
        break;
      case bookList:
        page = BookSearchScreen(args: (s.arguments as BookListArgs?) ?? const BookListArgs());
        break;
      case cart:
        page = const CartScreen();
        break;
      case wishlist:
        page = const WishlistScreen();
        break;
      case orders:
        page = const OrdersScreen();
        break;
      case checkout:
        page = const CheckoutScreen();
        break;
      case orderDetails:
        page = OrderDetailsScreen(orderId: s.arguments as String);
        break;
      case editProfile:
        page = const EditProfileScreen();
        break;
      case addresses:
        page = AddressesScreen(selectMode: (s.arguments as bool?) ?? false);
        break;
      case payments:
        page = PaymentMethodsScreen(selectMode: (s.arguments as bool?) ?? false);
        break;
      case settings:
        page = const SettingsScreen();
        break;
      case admin:
        page = const AdminPanelScreen();
        break;

      default:
        page = const SplashScreen();
    }
    return MaterialPageRoute(builder: (_) => page, settings: s);
  }
}
