import 'package:cloud_firestore/cloud_firestore.dart';
import '../config/app_config.dart';

class Product {
  final String id;
  final String name;
  final String brand;
  final String description;
  final String imageUrl; // web link OR base64 text of a picked photo
  final String category;
  final double price; // selling price
  final double mrp; // original price
  final double rating;
  final int ratingCount;
  final List<String> sizes;
  final DateTime? createdAt;

  Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.description,
    required this.imageUrl,
    required this.category,
    required this.price,
    required this.mrp,
    required this.rating,
    required this.ratingCount,
    required this.sizes,
    this.createdAt,
  });

  int get discountPercent {
    if (mrp > price && mrp > 0) {
      return (((mrp - price) / mrp) * 100).round();
    }
    return 0;
  }

  bool get hasDiscount => discountPercent > 0;

  factory Product.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    final price = (d['price'] ?? 0).toDouble();
    final mrp = (d['mrp'] ?? price).toDouble();

    List<String> sizes = [];
    final raw = d['sizes'];
    if (raw is List) {
      sizes = raw.map((e) => e.toString()).toList();
    } else if (raw is Map) {
      sizes = raw.keys.map((e) => e.toString()).toList();
    }
    if (sizes.isEmpty) sizes = List<String>.from(allSizes);

    return Product(
      id: doc.id,
      name: d['name'] ?? '',
      brand: d['brand'] ?? '',
      description: d['description'] ?? '',
      imageUrl: d['imageUrl'] ?? '',
      category: d['category'] ?? 'Other',
      price: price,
      mrp: mrp,
      rating: (d['rating'] ?? 0).toDouble(),
      ratingCount: (d['ratingCount'] ?? 0).toInt(),
      sizes: sizes,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
