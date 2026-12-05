import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_config.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/common_widgets.dart';
import '../widgets/product_image.dart';
import '../widgets/responsive.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String? _size;
  bool _sizeError = false;

  @override
  void initState() {
    super.initState();
    if (widget.product.sizes.length == 1) _size = widget.product.sizes.first;
  }

  void _addToBag() {
    if (_size == null) {
      setState(() => _sizeError = true);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please select a size')));
      return;
    }
    context.read<CartProvider>().add(widget.product, _size!);
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added to bag (Size $_size)')));
  }

  /// Everything about the product except the image and the buttons.
  List<Widget> _info(Product p) {
    return [
      Text(p.brand.isEmpty ? shopName : p.brand,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      const SizedBox(height: 2),
      Text(p.name, style: TextStyle(fontSize: 15, color: Colors.grey.shade700)),
      const SizedBox(height: 10),
      Row(
        children: [
          RatingBadge(rating: p.rating, count: p.ratingCount, showCount: true),
          if (p.rating > 0) const SizedBox(width: 10),
          Chip(
            label: Text(p.category),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
      const SizedBox(height: 10),
      PriceRow(p, large: true),
      const SizedBox(height: 2),
      Text('Inclusive of all taxes',
          style: TextStyle(color: Colors.green.shade700, fontSize: 12)),
      const Divider(height: 32),
      Row(
        children: [
          const Text('SELECT SIZE',
              style: TextStyle(fontWeight: FontWeight.bold)),
          if (_sizeError && _size == null) ...[
            const SizedBox(width: 10),
            Text('Please select a size',
                style: TextStyle(color: Colors.red.shade700, fontSize: 12)),
          ],
        ],
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: p.sizes.map((s) {
          final selected = _size == s;
          return GestureDetector(
            onTap: () => setState(() {
              _size = s;
              _sizeError = false;
            }),
            child: Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? Colors.pink.shade50 : Colors.white,
                border: Border.all(
                  color: selected ? brandColor : Colors.grey.shade400,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Text(s,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: selected ? brandColor : Colors.black87)),
            ),
          );
        }).toList(),
      ),
      const Divider(height: 32),
      ...shopPerks.map(
            (t) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Icon(Icons.check_circle_outline,
                  size: 20, color: Colors.green.shade700),
              const SizedBox(width: 10),
              Expanded(child: Text(t)),
            ],
          ),
        ),
      ),
      if (p.description.isNotEmpty) ...[
        const Divider(height: 32),
        const Text('PRODUCT DETAILS',
            style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(p.description, style: const TextStyle(height: 1.4)),
      ],
      const SizedBox(height: 20),
    ];
  }

  /// The Wishlist + Add to Bag buttons.
  Widget _actions(Product p, bool wished) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            icon: Icon(wished ? Icons.favorite : Icons.favorite_border,
                color: brandColor),
            label: const Text('Wishlist'),
            onPressed: () => context.read<WishlistProvider>().toggle(p.id),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            icon: const Icon(Icons.shopping_bag_outlined),
            label: const Text('ADD TO BAG',
                style: TextStyle(fontWeight: FontWeight.bold)),
            onPressed: _addToBag,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final wished =
    context.select<WishlistProvider, bool>((w) => w.isWished(p.id));
    // Tablet and laptop: image on the left, details on the right.
    final wide = MediaQuery.sizeOf(context).width >= 800;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: shopAppBar(
        actions: [
          IconButton(
            icon: Icon(wished ? Icons.favorite : Icons.favorite_border,
                color: wished ? brandColor : null),
            onPressed: () => context.read<WishlistProvider>().toggle(p.id),
          ),
        ],
      ),
      body: ResponsiveCenter(
        maxWidth: 1100,
        child: wide
            ? SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AspectRatio(
                    aspectRatio: 0.85,
                    child: ProductImage(p.imageUrl,
                        width: double.infinity, fit: BoxFit.cover),
                  ),
                ),
              ),
              const SizedBox(width: 32),
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ..._info(p),
                    _actions(p, wished),
                  ],
                ),
              ),
            ],
          ),
        )
            : ListView(
          children: [
            ProductImage(p.imageUrl,
                height: 420, width: double.infinity, fit: BoxFit.cover),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _info(p),
              ),
            ),
          ],
        ),
      ),
      // On phones the buttons stay fixed at the bottom. On wide screens
      // they sit inside the details column instead.
      bottomNavigationBar: wide
          ? null
          : SafeArea(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Colors.grey.shade300)),
          ),
          child: ResponsiveCenter(
            maxWidth: 700,
            child: _actions(p, wished),
          ),
        ),
      ),
    );
  }
}
