import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WishlistProvider extends ChangeNotifier {
  final Set<String> _ids = {};
  StreamSubscription? _authSub;
  StreamSubscription? _wishSub;

  WishlistProvider() {
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      _wishSub?.cancel();
      _ids.clear();
      if (user != null) {
        _wishSub = FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('wishlist')
            .snapshots()
            .listen((snap) {
          _ids
            ..clear()
            ..addAll(snap.docs.map((d) => d.id));
          notifyListeners();
        }, onError: (_) {});
      }
      notifyListeners();
    });
  }

  Set<String> get ids => _ids;

  bool isWished(String productId) => _ids.contains(productId);

  Future<void> toggle(String productId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('wishlist')
        .doc(productId);

    if (_ids.contains(productId)) {
      _ids.remove(productId);
      notifyListeners();
      await ref.delete();
    } else {
      _ids.add(productId);
      notifyListeners();
      await ref.set({'addedAt': FieldValue.serverTimestamp()});
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _wishSub?.cancel();
    super.dispose();
  }
}
