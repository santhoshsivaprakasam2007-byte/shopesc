import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'chatbot_screen.dart';
import '../providers/cart_provider.dart';
import 'home_tab.dart';
import 'categories_tab.dart';
import 'wishlist_tab.dart';
import 'cart_screen.dart';
import 'account_tab.dart';

// The main screen with the bottom navigation bar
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

    final pages = <Widget>[
      const HomeTab(),
      const CategoriesTab(),
      const WishlistTab(),
      CartTab(onShopNow: () => setState(() => _index = 0)),
      const AccountTab(),
    ];

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.chat_bubble_outline),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ChatbotScreen()),
        ),
      ),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home'),
          const NavigationDestination(
              icon: Icon(Icons.grid_view),
              selectedIcon: Icon(Icons.grid_view),
              label: 'Categories'),
          const NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'Wishlist'),
          NavigationDestination(
              icon: Badge(
                isLabelVisible: cartCount > 0,
                label: Text('$cartCount'),
                child: const Icon(Icons.shopping_bag_outlined),
              ),
              selectedIcon: const Icon(Icons.shopping_bag),
              label: 'Bag'),
          const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Account'),
        ],
      ),
    );
  }
}
