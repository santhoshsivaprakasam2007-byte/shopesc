import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/common_widgets.dart';
import '../widgets/product_image.dart';
import '../config/app_config.dart';
import 'checkout_screen.dart';

// "Bag" tab
class CartTab extends StatelessWidget {
  final VoidCallback onShopNow;
  const CartTab({super.key, required this.onShopNow});

  Widget _qtyButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 18),
      ),
    );
  }

  Widget _line(String label, String value, {Color? color, bool bold = false}) {
    final style = TextStyle(
        color: color,
        fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        fontSize: bold ? 16 : 14);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: style),
          const Spacer(),
          Text(value, style: style),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final items = cart.items.values.toList();

    if (items.isEmpty) {
      return Scaffold(
        appBar: shopAppBar(text: 'My Bag', showBack: false),
        body: EmptyState(
          icon: Icons.shopping_bag_outlined,
          title: 'Your bag is empty',
          subtitle: 'Add some T-shirts you love',
          buttonText: 'START SHOPPING',
          onButton: onShopNow,
        ),
      );
    }

    return Scaffold(
      appBar: shopAppBar(text: 'My Bag (${cart.count})', showBack: false),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          ...items.map((item) {
            final p = item.product;
            return Card(
              elevation: 0,
              color: Colors.white,
              margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 90,
                        height: 115,
                        child: ProductImage(p.imageUrl, fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.brand.isEmpty ? shopName : p.brand,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold)),
                          Text(p.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: Colors.grey.shade700, fontSize: 13)),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text('Size: ${item.size}',
                                style: const TextStyle(fontSize: 12)),
                          ),
                          const SizedBox(height: 8),
                          PriceRow(p),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _qtyButton(Icons.remove,
                                      () => cart.decrease(item.key)),
                              Padding(
                                padding:
                                const EdgeInsets.symmetric(horizontal: 12),
                                child: Text('${item.quantity}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                              ),
                              _qtyButton(Icons.add,
                                      () => cart.add(item.product, item.size)),
                              const Spacer(),
                              TextButton(
                                onPressed: () => cart.remove(item.key),
                                child: const Text('Remove'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          // Price details
          Card(
            elevation: 0,
            color: Colors.white,
            margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('PRICE DETAILS',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 8),
                  _line('Total MRP', rupees(cart.totalMrp)),
                  if (cart.discount > 0)
                    _line('Discount on MRP', '- ${rupees(cart.discount)}',
                        color: Colors.green.shade700),
                  _line(
                    'Delivery fee',
                    cart.delivery == 0 ? 'FREE' : rupees(cart.delivery),
                    color: cart.delivery == 0 ? Colors.green.shade700 : null,
                  ),
                  const Divider(height: 20),
                  _line('Total Amount', rupees(cart.grandTotal), bold: true),
                  if (cart.delivery > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'Add items worth ${rupees(freeDeliveryAbove - cart.subtotal)} more for free delivery',
                        style: TextStyle(
                            color: Colors.orange.shade800, fontSize: 12),
                      ),
                    ),
                  if (cart.discount > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        'You will save ${rupees(cart.discount)} on this order',
                        style: TextStyle(
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade300)),
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total', style: TextStyle(color: Colors.grey.shade600)),
                Text(rupees(cart.grandTotal),
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CheckoutScreen()),
                ),
                child: const Text('PLACE ORDER',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
