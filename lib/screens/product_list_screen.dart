import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../config/app_config.dart';
import '../models/product.dart';
import '../widgets/common_widgets.dart';
import '../widgets/product_card.dart';

enum SortOption { newest, priceLow, priceHigh, discount, rating }

const Map<SortOption, String> _sortLabels = {
  SortOption.newest: "What's New",
  SortOption.priceLow: 'Price: Low to High',
  SortOption.priceHigh: 'Price: High to Low',
  SortOption.discount: 'Better Discount',
  SortOption.rating: 'Customer Rating',
};

final DateTime _epoch = DateTime(2000);

// Shows a list of products: all, one category, or search results
class ProductListScreen extends StatefulWidget {
  final String? category;
  final bool autofocusSearch;

  const ProductListScreen({
    super.key,
    this.category,
    this.autofocusSearch = false,
  });

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  String _search = '';
  SortOption _sort = SortOption.newest;
  late String? _category = widget.category;

  void _sortList(List<Product> list) {
    switch (_sort) {
      case SortOption.priceLow:
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortOption.priceHigh:
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case SortOption.discount:
        list.sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
        break;
      case SortOption.rating:
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case SortOption.newest:
        list.sort((a, b) =>
            (b.createdAt ?? _epoch).compareTo(a.createdAt ?? _epoch));
        break;
    }
  }

  void _showSort() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('SORT BY',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            ..._sortLabels.entries.map(
                  (e) => ListTile(
                title: Text(e.value),
                trailing: _sort == e.key
                    ? const Icon(Icons.check_circle, color: brandColor)
                    : null,
                onTap: () {
                  setState(() => _sort = e.key);
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hint = widget.category != null
        ? 'Search in ${widget.category}'
        : 'Search for T-shirts, brands...';

    return Scaffold(
      appBar: shopAppBar(
        title: TextField(
          autofocus: widget.autofocusSearch,
          onChanged: (v) => setState(() => _search = v.trim().toLowerCase()),
          decoration: InputDecoration(
            hintText: hint,
            border: InputBorder.none,
          ),
        ),
        actions: [
          IconButton(
              icon: const Icon(Icons.sort),
              tooltip: 'Sort',
              onPressed: _showSort),
        ],
      ),
      body: Column(
        children: [
          if (widget.category == null)
            Container(
              color: Colors.white,
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('All'),
                      selected: _category == null,
                      onSelected: (_) => setState(() => _category = null),
                    ),
                  ),
                  ...shopCategories.map(
                        (c) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c.name),
                        selected: _category == c.name,
                        onSelected: (_) => setState(() => _category = c.name),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream:
              FirebaseFirestore.instance.collection('products').snapshots(),
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(child: Text('Error: ${snap.error}'));
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final products = snap.data!.docs
                    .map((d) => Product.fromDoc(d))
                    .where((p) =>
                (_category == null || p.category == _category) &&
                    (_search.isEmpty ||
                        p.name.toLowerCase().contains(_search) ||
                        p.brand.toLowerCase().contains(_search) ||
                        p.category.toLowerCase().contains(_search)))
                    .toList();
                _sortList(products);

                if (products.isEmpty) {
                  return const EmptyState(
                    icon: Icons.search_off,
                    title: 'No products found',
                    subtitle: 'Try a different search or category',
                  );
                }

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                      child: Row(
                        children: [
                          Text('${products.length} items',
                              style: TextStyle(color: Colors.grey.shade700)),
                          const Spacer(),
                          Text(_sortLabels[_sort]!,
                              style: TextStyle(color: Colors.grey.shade700)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: GridView.builder(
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
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
