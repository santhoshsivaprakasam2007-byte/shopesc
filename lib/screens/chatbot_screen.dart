import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../widgets/product_image.dart';

// ====== EDIT THESE TO MATCH YOUR SHOP ======
const String botName = 'TeeHub Assistant';
const double freeDeliveryAbove = 499;
const double deliveryFee = 49;
const int returnDays = 7;
const String supportEmail = 'support@teehub.com';
// ===========================================

double _num(dynamic v) =>
    v is num ? v.toDouble() : (double.tryParse('${v ?? ''}') ?? 0);

String _rs(double v) => '₹${v.toStringAsFixed(0)}';

/// Reads a product straight from Firestore.
/// If your field names are different, change them in fromDoc() below.
class _P {
  final String id, name, brand, category, description, imageUrl;
  final double price, mrp, rating;
  final List<String> sizes;

  _P({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.mrp,
    required this.rating,
    required this.sizes,
  });

  factory _P.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final price = _num(d['price'] ?? d['sellingPrice']);
    var mrp = _num(d['mrp']);
    if (mrp < price) mrp = price;
    return _P(
      id: doc.id,
      name: '${d['name'] ?? ''}',
      brand: '${d['brand'] ?? ''}',
      category: '${d['category'] ?? ''}',
      description: '${d['description'] ?? ''}',
      imageUrl: '${d['imageUrl'] ?? ''}',
      price: price,
      mrp: mrp,
      rating: _num(d['rating']),
      sizes: d['sizes'] is List
          ? (d['sizes'] as List).map((e) => '$e').toList()
          : <String>[],
    );
  }

  int get discount => mrp > price ? (((mrp - price) / mrp) * 100).round() : 0;

  String get details {
    final b = StringBuffer(name);
    if (brand.isNotEmpty) b.write(' by $brand');
    b.write('\nPrice: ${_rs(price)}');
    if (discount > 0) b.write(' (MRP ${_rs(mrp)}, $discount% off)');
    if (rating > 0) b.write('\nRating: ${rating.toStringAsFixed(1)} / 5');
    if (sizes.isNotEmpty) b.write('\nSizes: ${sizes.join(', ')}');
    if (description.isNotEmpty) b.write('\n$description');
    return b.toString();
  }
}

class _Msg {
  final String text;
  final bool isUser;
  final List<_P> products;
  _Msg(this.text, this.isUser, [this.products = const []]);
}

class ChatbotScreen extends StatefulWidget {
  /// Optional: open your product detail page when a card is tapped.
  final void Function(String productId)? onProductTap;
  const ChatbotScreen({super.key, this.onProductTap});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final List<_Msg> _msgs = [];
  List<_P> _products = [];
  bool _loading = true;
  bool _typing = false;

  static const _chips = [
    '🔥 Best offers',
    '⭐ Top rated',
    '💰 Under ₹500',
    '📏 Size help',
    '🚚 Delivery',
    '↩️ Returns',
    '💳 Payment',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final snap =
      await FirebaseFirestore.instance.collection('products').get();
      _products = snap.docs.map(_P.fromDoc).toList();
    } catch (_) {
      _products = [];
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
      _msgs.add(_Msg(
          'Hi! 👋 I am $botName. Ask me about our t-shirts: price, sizes, '
              'offers, delivery or returns. You can also type a product name or '
              'something like "black t-shirt under 500".',
          false));
    });
  }

  Future<void> _send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || _typing) return;
    _ctrl.clear();
    setState(() {
      _msgs.add(_Msg(text, true));
      _typing = true;
    });
    _scrollDown();
    await Future.delayed(const Duration(milliseconds: 600));
    final reply = _reply(text);
    if (!mounted) return;
    setState(() {
      _msgs.add(reply);
      _typing = false;
    });
    _scrollDown();
  }

  void _scrollDown() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent + 300,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  // ---------------- THE BOT'S BRAIN ----------------

  static const _stop = {
    'the', 'and', 'for', 'what', 'which', 'you', 'have', 'any', 'show', 'tell',
    'about', 'price', 'size', 'sizes', 'how', 'much', 'does', 'with', 'can',
    'get', 'want', 'need', 'best', 'good', 'shirt', 'shirts', 'tshirt',
    'tshirts', 'tee', 'tees', 'under', 'below', 'please', 'this', 'that',
    'are', 'there', 'your', 'our', 'cost', 'available', 'details', 'detail',
    'me', 'my', 'is', 'in', 'of', 'to', 'a', 'it',
  };

  List<_P> _search(String t) {
    final tokens = t
        .split(RegExp(r'[^a-z0-9]+'))
        .where((w) => w.length >= 3 && !_stop.contains(w))
        .toList();
    if (tokens.isEmpty) return [];
    final scored = <MapEntry<_P, int>>[];
    for (final p in _products) {
      final n = p.name.toLowerCase();
      final b = p.brand.toLowerCase();
      final c = p.category.toLowerCase();
      final d = p.description.toLowerCase();
      var s = 0;
      for (final w in tokens) {
        if (n.contains(w)) s += 3;
        if (b.contains(w)) s += 2;
        if (c.contains(w)) s += 2;
        if (d.contains(w)) s += 1;
      }
      if (s > 0) scored.add(MapEntry(p, s));
    }
    scored.sort((a, b) => b.value.compareTo(a.value));
    return scored.take(5).map((e) => e.key).toList();
  }

  _Msg _reply(String raw) {
    final t = raw.toLowerCase().trim();
    bool has(List<String> w) => w.any((x) => t.contains(x));

    if (_products.isEmpty) {
      return _Msg(
          'Our catalogue is empty right now. Please check back soon, or '
              'write to $supportEmail.',
          false);
    }

    if (RegExp(r'^(hi+|hello+|hey+|hlo+|good (morning|afternoon|evening))\b')
        .hasMatch(t)) {
      return _Msg('Hello! 😊 How can I help you find the perfect t-shirt?', false);
    }
    if (has(['thank', 'thanks', 'thx'])) {
      return _Msg('You are welcome! Anything else you want to know?', false);
    }
    if (RegExp(r'^(bye|goodbye|ok bye)').hasMatch(t)) {
      return _Msg('Bye! Happy shopping 👕', false);
    }

    // A specific product mentioned?
    final matches = _search(t);

    // Size questions
    if (has(['size', 'fit', 'chest', 'measure', 'xl', 'xxl'])) {
      if (matches.isNotEmpty && matches.first.sizes.isNotEmpty) {
        final p = matches.first;
        return _Msg('${p.name} is available in: ${p.sizes.join(', ')}.', false,
            [p]);
      }
      return _Msg(
          'Typical chest size guide (in inches):\n'
              'S: 38  |  M: 40  |  L: 42  |  XL: 44  |  XXL: 46\n\n'
              'Tip: for a regular fit choose your usual size. For an oversized '
              'look go one size up. Tell me a product name and I will show its '
              'available sizes.',
          false);
    }

    // Material / care
    if (has(['cotton', 'fabric', 'material', 'wash', 'shrink', 'quality'])) {
      if (matches.isNotEmpty && matches.first.description.isNotEmpty) {
        final p = matches.first;
        return _Msg('${p.name}:\n${p.description}', false, [p]);
      }
      return _Msg(
          'Please tell me which t-shirt you mean, and I will share its '
              'description and fabric details.',
          false);
    }

    // Delivery
    if (has(['deliver', 'shipping', 'ship ', 'how long', 'days to', 'arrive'])) {
      return _Msg(
          'Delivery is FREE on orders above ${_rs(freeDeliveryAbove)}. '
              'Below that, a ${_rs(deliveryFee)} delivery fee applies. '
              'You can track your order in Account → My Orders.',
          false);
    }

    // Returns
    if (has(['return', 'refund', 'exchange', 'replace', 'cancel'])) {
      return _Msg(
          'You can return or exchange an item within $returnDays days of '
              'delivery if it is unused and has its tags. For help, write to '
              '$supportEmail.',
          false);
    }

    // Payment
    if (has(['payment', 'pay', 'cod', 'cash', 'upi', 'card'])) {
      return _Msg(
          'Right now we accept Cash on Delivery. Online payment (UPI and '
              'cards) is coming soon.',
          false);
    }

    // Order tracking
    if (has(['track', 'my order', 'order status', 'where is my'])) {
      return _Msg(
          'Open Account → My Orders to see your order status: Ordered, '
              'Shipped or Delivered.',
          false);
    }

    // Offers
    if (has(['offer', 'discount', 'deal', 'sale', 'off '])) {
      final list = [..._products]..sort((a, b) => b.discount.compareTo(a.discount));
      final top = list.where((p) => p.discount > 0).take(6).toList();
      if (top.isEmpty) {
        return _Msg('No discounts running right now. Check back soon!', false);
      }
      return _Msg('Here are our biggest discounts 🔥', false, top);
    }

    // Top rated
    if (has(['top rated', 'rating', 'popular', 'bestseller', 'best seller', 'best'])) {
      final list = [..._products]..sort((a, b) => b.rating.compareTo(a.rating));
      return _Msg('Our top-rated t-shirts ⭐', false, list.take(6).toList());
    }

    // Cheapest
    if (has(['cheap', 'lowest', 'low price', 'affordable'])) {
      final list = [..._products]..sort((a, b) => a.price.compareTo(b.price));
      return _Msg('Our most affordable t-shirts 💰', false, list.take(6).toList());
    }

    // Budget and/or category
    final budget = RegExp(
        r'(?:under|below|less than|within|upto|up to|max|budget)\D{0,6}(\d{2,5})')
        .firstMatch(t);
    final cats = _products
        .map((p) => p.category)
        .where((c) => c.trim().isNotEmpty)
        .toSet();
    String? cat;
    for (final c in cats) {
      if (t.contains(c.toLowerCase())) cat = c;
    }
    if (budget != null || cat != null) {
      var pool = _products.toList();
      if (cat != null) pool = pool.where((p) => p.category == cat).toList();
      String label = '';
      if (budget != null) {
        final limit = double.parse(budget.group(1)!);
        pool = pool.where((p) => p.price <= limit).toList();
        label = ' under ${_rs(limit)}';
      }
      if (pool.isEmpty) {
        return _Msg(
            'Sorry, I could not find any${cat != null ? ' $cat' : ''} '
                't-shirts$label. Try a higher budget or another category.',
            false);
      }
      pool.sort((a, b) => b.rating.compareTo(a.rating));
      return _Msg(
          'I found ${pool.length} t-shirt${pool.length > 1 ? 's' : ''}'
              '${cat != null ? ' in $cat' : ''}$label:',
          false,
          pool.take(6).toList());
    }

    // Product name / keyword search
    if (matches.isNotEmpty) {
      if (matches.length == 1) {
        return _Msg(matches.first.details, false, matches);
      }
      return _Msg('Here is what I found:', false, matches);
    }

    // Help / categories
    if (has(['categor', 'what do you sell', 'what do you have'])) {
      return _Msg(
          cats.isEmpty
              ? 'We sell t-shirts. Ask me for offers or top-rated ones!'
              : 'Our categories: ${cats.join(', ')}. Type a category name '
              'to see t-shirts.',
          false);
    }
    if (has(['contact', 'help', 'support', 'human', 'agent', 'call'])) {
      return _Msg('You can reach our team at $supportEmail.', false);
    }

    return _Msg(
        'Sorry, I did not understand that 🙁\n'
            'Try: "black t-shirt", "under 500", "best offers", "size help" or '
            '"delivery". Or write to $supportEmail.',
        false);
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(children: [
          CircleAvatar(
            backgroundColor: primary.withOpacity(0.15),
            child: Icon(Icons.smart_toy_outlined, color: primary),
          ),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text(botName, style: TextStyle(fontSize: 16)),
            const Text('Online',
                style: TextStyle(fontSize: 12, color: Colors.green)),
          ]),
        ]),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(children: [
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.all(12),
            itemCount: _msgs.length + (_typing ? 1 : 0),
            itemBuilder: (_, i) {
              if (i == _msgs.length) return _typingBubble();
              return _bubble(_msgs[i], primary);
            },
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: _chips.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) => ActionChip(
              label: Text(_chips[i]),
              onPressed: () => _send(_chips[i]
                  .replaceAll(RegExp(r'^[^\w₹]+'), '')
                  .trim()),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  textInputAction: TextInputAction.send,
                  onSubmitted: _send,
                  decoration: InputDecoration(
                    hintText: 'Ask about t-shirts...',
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                backgroundColor: primary,
                child: IconButton(
                  icon: const Icon(Icons.send,
                      color: Colors.white, size: 20),
                  onPressed: () => _send(_ctrl.text),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _bubble(_Msg m, Color primary) {
    final align = m.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(crossAxisAlignment: align, children: [
        Container(
          constraints:
          BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: m.isUser ? primary : Colors.grey.shade200,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(m.isUser ? 16 : 4),
              bottomRight: Radius.circular(m.isUser ? 4 : 16),
            ),
          ),
          child: Text(m.text,
              style: TextStyle(
                  color: m.isUser ? Colors.white : Colors.black87,
                  height: 1.35)),
        ),
        if (m.products.isNotEmpty)
          SizedBox(
            height: 215,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(top: 8),
              itemCount: m.products.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) => _card(m.products[i]),
            ),
          ),
      ]),
    );
  }

  Widget _card(_P p) {
    return GestureDetector(
      onTap: widget.onProductTap == null ? null : () => widget.onProductTap!(p.id),
      child: Container(
        width: 150,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            height: 120,
            width: 150,
            child: ProductImage(p.imageUrl, width: 150, fit: BoxFit.cover),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 2),
                  Row(children: [
                    Text(_rs(p.price),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    if (p.discount > 0) ...[
                      const SizedBox(width: 6),
                      Text('${p.discount}% off',
                          style: const TextStyle(
                              color: Colors.green, fontSize: 12)),
                    ],
                  ]),
                  if (p.rating > 0)
                    Text('⭐ ${p.rating.toStringAsFixed(1)}',
                        style: const TextStyle(fontSize: 12)),
                ]),
          ),
        ]),
      ),
    );
  }

  Widget _typingBubble() => Align(
    alignment: Alignment.centerLeft,
    child: Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16)),
      child: const Text('typing...',
          style: TextStyle(color: Colors.black54)),
    ),
  );

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }
}
