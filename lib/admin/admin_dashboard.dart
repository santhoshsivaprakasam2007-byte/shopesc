import 'package:flutter/material.dart';
import '../widgets/product_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import 'admin_config.dart';
import 'admin_product_form.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    // Safety check: only the admin can open this page
    if (!isAdmin()) {
      return Scaffold(
        appBar: AppBar(title: const Text('Admin Panel')),
        body: const Center(child: Text('Access denied')),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Panel'),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
              onPressed: () => FirebaseAuth.instance.signOut(),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.inventory_2), text: 'Products'),
              Tab(icon: Icon(Icons.receipt_long), text: 'Orders'),
            ],
          ),
        ),
        body: const TabBarView(children: [_ProductsTab(), _OrdersTab()]),
      ),
    );
  }
}

// ---------------- PRODUCTS TAB ----------------
class _ProductsTab extends StatelessWidget {
  const _ProductsTab();

  Future<void> _delete(BuildContext context, Product p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete product?'),
        content: Text('"${p.name}" will be removed from the shop.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      await FirebaseFirestore.instance
          .collection('products')
          .doc(p.id)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add T-Shirt'),
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const AdminProductForm())),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('products').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final products =
          snapshot.data!.docs.map((d) => Product.fromDoc(d)).toList();
          if (products.isEmpty) {
            return const Center(child: Text('No products. Tap "Add T-Shirt".'));
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 90),
            itemCount: products.length,
            itemBuilder: (context, i) {
              final p = products[i];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: SizedBox(
                    child: ProductImage(p.imageUrl, fit: BoxFit.cover),
                  ),
                  title: Text(p.name),
                  subtitle: Text('₹${p.price.toStringAsFixed(0)}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.indigo),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => AdminProductForm(product: p)),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _delete(context, p),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ---------------- ORDERS TAB ----------------
class _OrdersTab extends StatelessWidget {
  const _OrdersTab();

  static const statuses = ['Pending', 'Shipped', 'Delivered', 'Cancelled'];

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('orders')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) return const Center(child: Text('No orders yet'));

        // Simple summary: total orders and revenue (cancelled not counted)
        double revenue = 0;
        for (final doc in docs) {
          final d = doc.data() as Map<String, dynamic>;
          if ((d['status'] ?? 'Pending') != 'Cancelled') {
            revenue += (d['total'] ?? 0).toDouble();
          }
        }

        return Column(
          children: [
            Container(
              width: double.infinity,
              color: Colors.indigo.shade50,
              padding: const EdgeInsets.all(12),
              child: Text(
                'Orders: ${docs.length}     Revenue: ₹${revenue.toStringAsFixed(0)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: docs.length,
                itemBuilder: (context, i) {
                  final doc = docs[i];
                  final d = doc.data() as Map<String, dynamic>;
                  final items =
                  (d['items'] as List? ?? []).cast<Map<String, dynamic>>();
                  final date = (d['createdAt'] as Timestamp?)?.toDate();
                  var status = (d['status'] ?? 'Pending') as String;
                  if (!statuses.contains(status)) status = 'Pending';

                  return Card(
                    margin:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(d['userEmail'] ?? 'Unknown customer',
                              style:
                              const TextStyle(fontWeight: FontWeight.bold)),
                          if (date != null)
                            Text('${date.day}/${date.month}/${date.year}',
                                style: const TextStyle(color: Colors.grey)),
                          const SizedBox(height: 8),
                          ...items.map(
                                  (e) => Text('• ${e['name']}  x${e['quantity']}')),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text('₹${d['total']}',
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.indigo)),
                              const Spacer(),
                              DropdownButton<String>(
                                value: status,
                                items: statuses
                                    .map((s) => DropdownMenuItem(
                                    value: s, child: Text(s)))
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    doc.reference.update({'status': v});
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
