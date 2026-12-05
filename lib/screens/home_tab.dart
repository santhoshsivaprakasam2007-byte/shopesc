import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../config/app_config.dart';
import '../models/product.dart';
import '../widgets/common_widgets.dart';
import '../widgets/product_card.dart';
import '../widgets/responsive.dart';
import 'product_list_screen.dart';

final DateTime _epoch = DateTime(2000);

/// Lets mouse and trackpad drag-scroll horizontal lists (banner, deals, categories)
/// on the website. Phones already support touch.
class _DragEverywhere extends MaterialScrollBehavior {
  const _DragEverywhere();
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    // Top Deals card size: slightly bigger on tablets and laptops.
    final dealW = isMobile(context) ? 165.0 : 200.0;
    final dealH = dealW / 0.57;

    return Scaffold(
      appBar: shopAppBar(
        showBack: false,
        title: const Row(
          children: [
            Icon(Icons.checkroom, color: brandColor),
            SizedBox(width: 8),
            Text(shopName,
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: brandColor,
                    fontSize: 22)),
          ],
        ),
      ),
      body: ScrollConfiguration(
        behavior: const _DragEverywhere(),
        child: ResponsiveCenter(
          maxWidth: 1200,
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

              final products =
              snap.data!.docs.map((d) => Product.fromDoc(d)).toList();
              products.sort((a, b) =>
                  (b.createdAt ?? _epoch).compareTo(a.createdAt ?? _epoch));

              final deals = products.where((p) => p.hasDiscount).toList()
                ..sort(
                        (a, b) => b.discountPercent.compareTo(a.discountPercent));
              final topDeals = deals.take(8).toList();

              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _SearchBox()),
                  const SliverToBoxAdapter(child: _BannerCarousel()),
                  const SliverToBoxAdapter(child: _CategoryRow()),
                  if (topDeals.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: SectionTitle(
                        'Top Deals',
                        onSeeAll: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const ProductListScreen()),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: dealH,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: topDeals.length,
                          separatorBuilder: (_, __) =>
                          const SizedBox(width: 10),
                          itemBuilder: (_, i) => SizedBox(
                              width: dealW, child: ProductCard(topDeals[i])),
                        ),
                      ),
                    ),
                  ],
                  const SliverToBoxAdapter(child: SectionTitle('Just For You')),
                  if (products.isEmpty)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: Center(child: Text('No products yet')),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                      // SliverLayoutBuilder gives the real width, so the grid
                      // fits every device: 1-2 columns on tiny or folded
                      // screens, 2 on phones, 3-4 on tablets, 5-6 on laptops.
                      sliver: SliverLayoutBuilder(
                        builder: (context, constraints) => SliverGrid(
                          gridDelegate: productGridDelegateForWidth(
                              constraints.crossAxisExtent),
                          delegate: SliverChildBuilderDelegate(
                                (context, i) => ProductCard(products[i]),
                            childCount: products.length,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => const ProductListScreen(autofocusSearch: true)),
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(Icons.search, color: Colors.grey.shade600),
            const SizedBox(width: 10),
            Expanded(
              child: Text('Search for T-shirts, brands and more',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey.shade600)),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerCarousel extends StatefulWidget {
  const _BannerCarousel();
  @override
  State<_BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<_BannerCarousel> {
  final _controller = PageController(viewportFraction: 0.92);
  Timer? _timer;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_controller.hasClients) return;
      final next = (_page + 1) % promoBanners.length;
      _controller.animateToPage(next,
          duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mobile = isMobile(context);
    return Column(
      children: [
        const SizedBox(height: 8),
        SizedBox(
          height: mobile ? 150 : 220, // taller banner on big screens
          child: PageView.builder(
            controller: _controller,
            itemCount: promoBanners.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) {
              final b = promoBanners[i];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: EdgeInsets.all(mobile ? 20 : 36),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    colors: b.colors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: mobile ? 26 : 38,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(b.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: Colors.white, fontSize: mobile ? 14 : 18)),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            promoBanners.length,
                (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: _page == i ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: _page == i ? brandColor : Colors.grey.shade400,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 12),
      height: 106,
      // Center + shrinkWrap: categories sit in the middle on wide screens
      // and still scroll sideways on phones.
      child: Center(
        child: ListView.separated(
          shrinkWrap: true,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: shopCategories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (context, i) {
            final c = shopCategories[i];
            return GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => ProductListScreen(category: c.name)),
              ),
              child: SizedBox(
                width: 66,
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.pink.shade50,
                      child: Icon(c.icon, color: brandColor, size: 28),
                    ),
                    const SizedBox(height: 6),
                    Text(c.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
