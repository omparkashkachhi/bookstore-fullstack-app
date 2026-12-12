import 'package:flutter/material.dart';

class NavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  const NavItem(this.icon, this.selectedIcon, this.label);
}

const navItems = <NavItem>[
  NavItem(Icons.home_outlined, Icons.home_rounded, 'Home'),
  NavItem(Icons.favorite_border_rounded, Icons.favorite_rounded, 'Wishlist'),
  NavItem(Icons.shopping_cart_outlined, Icons.shopping_cart_rounded, 'Cart'),
  NavItem(Icons.receipt_long_outlined, Icons.receipt_long_rounded, 'Orders'),
  NavItem(Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
];

Widget navIcon(NavItem item, bool selected, int cartCount, bool isCart) {
  final icon = Icon(selected ? item.selectedIcon : item.icon);
  if (isCart && cartCount > 0) {
    return Badge(label: Text('$cartCount'), child: icon);
  }
  return icon;
}

class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int cartCount;
  const AppBottomNav({super.key, required this.currentIndex, required this.onTap, required this.cartCount});

  @override
  Widget build(BuildContext context) => NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: onTap,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          for (int i = 0; i < navItems.length; i++)
            NavigationDestination(
              icon: navIcon(navItems[i], false, cartCount, i == 2),
              selectedIcon: navIcon(navItems[i], true, cartCount, i == 2),
              label: navItems[i].label,
            ),
        ],
      );
}
