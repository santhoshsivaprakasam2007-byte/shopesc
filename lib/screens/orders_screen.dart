import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/common_widgets.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: shopAppBar(text: 'My Orders'),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs.toList();
          // newest first
          docs.sort((a, b) {
            final ta = (a.data() as Map<String, dynamic>)['createdAt'];
            final tb = (b.data() as Map<String, dynamic>)['createdAt'];
            final da = ta is Timestamp ? ta.toDate() : DateTime.now();
            final db = tb is Timestamp ? tb.toDate() : DateTime.now();
            return db.compareTo(da);
          });

          if (docs.isEmpty) {
            return const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No orders yet',
              subtitle: 'Your orders will show up here',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 16),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final doc = docs[i];
              final d = doc.data() as Map<String, dynamic>;
              final items =
              (d['items'] as List? ?? []).cast<Map<String, dynamic>>();
              final status = (d['status'] ?? 'Pending') as String;
              final date = (d['createdAt'] as Timestamp?)?.toDate();
              final shortId = doc.id.substring(0, 6).toUpperCase();

              return Card(
                elevation: 0,
                color: Colors.white,
                margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('Order #$shortId',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold)),
                          const Spacer(),
                          if (date != null)
                            Text('${date.day}/${date.month}/${date.year}',
                                style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _StatusTracker(status: status),
                      const Divider(height: 24),
                      ...items.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                            '${e['quantity']} x ${e['name']}  (Size ${e['size'] ?? '-'})'),
                      )),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(d['payment']?.toString() ?? '',
                              style: TextStyle(color: Colors.grey.shade600)),
                          const Spacer(),
                          Text('Total: ₹${(d['total'] ?? 0).toStringAsFixed(0)}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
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

class _StatusTracker extends StatelessWidget {
  final String status;
  const _StatusTracker({required this.status});

  @override
  Widget build(BuildContext context) {
    if (status == 'Cancelled') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text('Order cancelled',
            style: TextStyle(color: Colors.red.shade700)),
      );
    }

    const steps = ['Pending', 'Shipped', 'Delivered'];
    const labels = ['Ordered', 'Shipped', 'Delivered'];
    var index = steps.indexOf(status);
    if (index < 0) index = 0;

    final children = <Widget>[];
    for (var i = 0; i < steps.length; i++) {
      children.add(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 11,
              backgroundColor:
              i <= index ? Colors.green.shade600 : Colors.grey.shade300,
              child: const Icon(Icons.check, size: 14, color: Colors.white),
            ),
            const SizedBox(height: 4),
            Text(labels[i], style: const TextStyle(fontSize: 11)),
          ],
        ),
      );
      if (i < steps.length - 1) {
        children.add(
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Container(
                height: 2,
                color: i < index ? Colors.green.shade600 : Colors.grey.shade300,
              ),
            ),
          ),
        );
      }
    }
    return Row(children: children);
  }
}
