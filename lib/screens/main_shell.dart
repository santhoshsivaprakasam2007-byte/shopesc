import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'chatbot_screen.dart';
import '../providers/cart_provider.dart';
import '../widgets/responsive.dart';
import 'home_tab.dart';
import 'categories_tab.dart';
import 'wishlist_tab.dart';
import 'cart_screen.dart';
import 'account_tab.dart';

// The main screen: bottom bar on phones, side menu on tablets and laptops.
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final cartCount = context.select<CartProvider, int>((c) => c.count);

    // No "const" in front of the tabs on purpose. It avoids the
    // "Not a constant expression" error.
    final pages = <Widget>[
      HomeTab(),
      CategoriesTab(),
      WishlistTab(),
      CartTab(onShopNow: () => setState(() => _index = 0)),
      AccountTab(),
    ];

    return ResponsiveShell(
      index: _index,
      onSelected: (i) => setState(() => _index = i),
      pages: pages,
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.chat_bubble_outline),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ChatbotScreen()),
        ),
      ),
      items: [
        const NavItem(
            label: 'Home',
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home)),
        const NavItem(
            label: 'Categories',
            icon: Icon(Icons.grid_view),
            selectedIcon: Icon(Icons.grid_view)),
        const NavItem(
            label: 'Wishlist',
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite)),
        NavItem(
          label: 'Bag',
          icon: Badge(
            isLabelVisible: cartCount > 0,
            label: Text('$cartCount'),
            child: const Icon(Icons.shopping_bag_outlined),
          ),
          selectedIcon: Badge(
            isLabelVisible: cartCount > 0,
            label: Text('$cartCount'),
            child: const Icon(Icons.shopping_bag),
          ),
        ),
        const NavItem(
            label: 'Account',
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person)),
      ],
    );
  }
}
