import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../components/bottom_navbar.dart';
import '../providers/book_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../providers/wishlist_provider.dart';
import '../screens/cart/cart_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/orders/orders_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/wishlist/wishlist_screen.dart';

/// Any screen can switch tabs:  mainTab.value = 2;
final ValueNotifier<int> mainTab = ValueNotifier<int>(0);

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});
  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  @override
  void initState() {
    super.initState();
    mainTab.value = 0;
    // Load everything the tabs need right after login.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookProvider>().loadHome();
      context.read<CartProvider>().load();
      context.read<WishlistProvider>().load();
      context.read<OrderProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = context.select<CartProvider, int>((c) => c.count);
    final wide = MediaQuery.sizeOf(context).width >= 800;

    return ValueListenableBuilder<int>(
      valueListenable: mainTab,
      builder: (context, index, _) {
        final body = IndexedStack(
          index: index,
          children: const [HomeScreen(), WishlistScreen(), CartScreen(), OrdersScreen(), ProfileScreen()],
        );

        return PopScope(
          canPop: index == 0,
          onPopInvoked: (didPop) {
            if (!didPop) mainTab.value = 0; // back button returns to Home first
          },
          child: Scaffold(
            body: wide
                ? Row(children: [
                    NavigationRail(
                      selectedIndex: index,
                      onDestinationSelected: (i) => mainTab.value = i,
                      labelType: NavigationRailLabelType.all,
                      destinations: [
                        for (int i = 0; i < navItems.length; i++)
                          NavigationRailDestination(
                            icon: navIcon(navItems[i], false, cartCount, i == 2),
                            selectedIcon: navIcon(navItems[i], true, cartCount, i == 2),
                            label: Text(navItems[i].label),
                          ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: body),
                  ])
                : body,
            bottomNavigationBar: wide
                ? null
                : AppBottomNav(currentIndex: index, onTap: (i) => mainTab.value = i, cartCount: cartCount),
          ),
        );
      },
    );
  }
}
