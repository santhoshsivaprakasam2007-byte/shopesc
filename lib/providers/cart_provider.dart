import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../config/app_config.dart';
import '../models/product.dart';

class CartItem {
  final Product product;
  final String size;
  int quantity;

  CartItem({required this.product, required this.size, this.quantity = 1});

  String get key => '${product.id}_$size';
}

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  Map<String, CartItem> get items => _items;
  int get count => _items.values.fold(0, (s, i) => s + i.quantity);

  double get subtotal =>
      _items.values.fold(0.0, (s, i) => s + i.product.price * i.quantity);

  double get totalMrp => _items.values.fold(
      0.0,
          (s, i) =>
      s +
          (i.product.mrp > i.product.price ? i.product.mrp : i.product.price) *
              i.quantity);

  double get discount => totalMrp - subtotal;

  double get delivery =>
      _items.isEmpty ? 0 : (subtotal >= freeDeliveryAbove ? 0 : deliveryFee);

  double get grandTotal => subtotal + delivery;

  void add(Product p, String size) {
    final key = '${p.id}_$size';
    if (_items.containsKey(key)) {
      _items[key]!.quantity++;
    } else {
      _items[key] = CartItem(product: p, size: size);
    }
    notifyListeners();
  }

  void decrease(String key) {
    if (!_items.containsKey(key)) return;
    if (_items[key]!.quantity > 1) {
      _items[key]!.quantity--;
    } else {
      _items.remove(key);
    }
    notifyListeners();
  }

  void remove(String key) {
    _items.remove(key);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  Future<void> placeOrder({
    required Map<String, String> address,
    required String payment,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _items.isEmpty) return;
    final db = FirebaseFirestore.instance;

    await db.collection('orders').add({
      'userId': user.uid,
      'userEmail': user.email,
      'status': 'Pending',
      'payment': payment,
      'address': address,
      'subtotal': subtotal,
      'delivery': delivery,
      'total': grandTotal,
      'createdAt': FieldValue.serverTimestamp(),
      'items': _items.values
          .map((i) => {
        'productId': i.product.id,
        'name': i.product.name,
        'brand': i.product.brand,
        'size': i.size,
        'price': i.product.price,
        'mrp': i.product.mrp,
        'quantity': i.quantity,
      })
          .toList(),
    });

    // Remember the address for next time (does not stop the order if it fails)
    try {
      await db
          .collection('users')
          .doc(user.uid)
          .set({'address': address}, SetOptions(merge: true));
    } catch (_) {}

    _items.clear();
    notifyListeners();
  }
}
