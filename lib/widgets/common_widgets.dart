import 'package:flutter/material.dart';
import '../models/product.dart';

AppBar shopAppBar({
  Widget? title,
  String? text,
  List<Widget>? actions,
  bool showBack = true,
}) {
  return AppBar(
    backgroundColor: Colors.white,
    foregroundColor: Colors.black87,
    elevation: 0,
    scrolledUnderElevation: 1,
    automaticallyImplyLeading: showBack,
    title: title ??
        (text != null
            ? Text(text,
            style:
            const TextStyle(fontWeight: FontWeight.w600, fontSize: 18))
            : null),
    actions: actions,
  );
}

String rupees(double v) => '₹${v.toStringAsFixed(0)}';

class RatingBadge extends StatelessWidget {
  final double rating;
  final int count;
  final bool showCount;

  const RatingBadge({
    super.key,
    required this.rating,
    this.count = 0,
    this.showCount = false,
  });

  @override
  Widget build(BuildContext context) {
    if (rating <= 0) return const SizedBox.shrink();
    final color = rating >= 4
        ? Colors.green.shade700
        : (rating >= 3 ? Colors.orange.shade700 : Colors.red.shade700);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration:
      BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(rating.toStringAsFixed(1),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold)),
          const SizedBox(width: 2),
          const Icon(Icons.star, color: Colors.white, size: 12),
          if (showCount && count > 0) ...[
            const SizedBox(width: 4),
            Text('| $count',
                style: const TextStyle(color: Colors.white, fontSize: 11)),
          ],
        ],
      ),
    );
  }
}

class PriceRow extends StatelessWidget {
  final Product product;
  final bool large;

  const PriceRow(this.product, {super.key, this.large = false});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      children: [
        Text(rupees(product.price),
            style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: large ? 22 : 14)),
        if (product.hasDiscount)
          Text(rupees(product.mrp),
              style: TextStyle(
                  color: Colors.grey,
                  fontSize: large ? 15 : 12,
                  decoration: TextDecoration.lineThrough)),
        if (product.hasDiscount)
          Text('${product.discountPercent}% OFF',
              style: TextStyle(
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.bold,
                  fontSize: large ? 15 : 12)),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const SectionTitle(this.title, {super.key, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
      child: Row(
        children: [
          Text(title,
              style:
              const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const Spacer(),
          if (onSeeAll != null)
            TextButton(onPressed: onSeeAll, child: const Text('See all')),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? buttonText;
  final VoidCallback? onButton;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.buttonText,
    this.onButton,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(title,
                style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600)),
            if (buttonText != null) ...[
              const SizedBox(height: 20),
              FilledButton(onPressed: onButton, child: Text(buttonText!)),
            ],
          ],
        ),
      ),
    );
  }
}
