import 'package:flutter/material.dart';

// ====== EDIT THESE TO CUSTOMISE YOUR SHOP ======
const String shopName = 'TeeHub';
const String shopTagline = 'Trendy T-shirts at the best prices';
const String supportEmail = 'support@example.com'; // change to your email

const Color brandColor = Color(0xFFD81B60);

// Delivery rules
const double freeDeliveryAbove = 499;
const double deliveryFee = 49;

// Sizes you can sell
const List<String> allSizes = ['S', 'M', 'L', 'XL', 'XXL'];

// Lines shown on the product page
const List<String> shopPerks = [
  'Free delivery on orders above ₹499',
  'Cash on delivery available',
  'Easy 7 days return & exchange',
];

class ShopCategory {
  final String name;
  final IconData icon;
  const ShopCategory(this.name, this.icon);
}

const List<ShopCategory> shopCategories = [
  ShopCategory('Men', Icons.man),
  ShopCategory('Women', Icons.woman),
  ShopCategory('Kids', Icons.child_care),
  ShopCategory('Oversized', Icons.checkroom),
  ShopCategory('Polo', Icons.dry_cleaning),
  ShopCategory('Printed', Icons.brush),
];

class PromoBanner {
  final String title;
  final String subtitle;
  final List<Color> colors;
  const PromoBanner(this.title, this.subtitle, this.colors);
}

const List<PromoBanner> promoBanners = [
  PromoBanner('Flat 50% OFF', 'On all printed T-shirts',
      [Color(0xFFD81B60), Color(0xFFFF7043)]),
  PromoBanner('New Arrivals', 'Oversized fits are here',
      [Color(0xFF5E35B1), Color(0xFF3949AB)]),
  PromoBanner('Free Delivery', 'On orders above ₹499',
      [Color(0xFF00897B), Color(0xFF43A047)]),
];
