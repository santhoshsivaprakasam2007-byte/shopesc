import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/common_widgets.dart';
import '../widgets/product_card.dart';

class WishlistTab extends StatelessWidget {
  const WishlistTab({super.key});

  @override
  Widget build(BuildContext context) {
    final wish = context.watch<WishlistProvider>();

    return Scaffold(
      appBar: shopAppBar(text: 'My Wishlist', showBack: false),
      body: wish.ids.isEmpty
          ? const EmptyState(
        icon: Icons.favorite_border,
        title: 'Your wishlist is empty',
        subtitle: 'Tap the heart on any T-shirt to save it here',
      )
          : StreamBuilder<QuerySnapshot>(
        stream:
        FirebaseFirestore.instance.collection('products').snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final products = snap.data!.docs
              .map((d) => Product.fromDoc(d))
              .where((p) => wish.ids.contains(p.id))
              .toList();

          if (products.isEmpty) {
            return const EmptyState(
              icon: Icons.favorite_border,
              title: 'Your wishlist is empty',
              subtitle: 'Tap the heart on any T-shirt to save it here',
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.58,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: products.length,
            itemBuilder: (_, i) => ProductCard(products[i]),
          );
        },
      ),
    );
  }
}
