import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../config/app_config.dart';
import '../providers/cart_provider.dart';
import '../widgets/common_widgets.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _pincode = TextEditingController();
  final _city = TextEditingController();
  final _line = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadSavedAddress();
  }

  // Fill the form with the address used last time
  Future<void> _loadSavedAddress() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final data = doc.data();
      final a = data?['address'];
      if (a is Map && mounted) {
        setState(() {
          _name.text = (a['name'] ?? '').toString();
          _phone.text = (a['phone'] ?? '').toString();
          _pincode.text = (a['pincode'] ?? '').toString();
          _city.text = (a['city'] ?? '').toString();
          _line.text = (a['line'] ?? '').toString();
        });
      }
    } catch (_) {}
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;

    final cart = context.read<CartProvider>();
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _loading = true);
    try {
      await cart.placeOrder(
        address: {
          'name': _name.text.trim(),
          'phone': _phone.text.trim(),
          'pincode': _pincode.text.trim(),
          'city': _city.text.trim(),
          'line': _line.text.trim(),
        },
        payment: 'Cash on Delivery',
      );
      nav.popUntil((r) => r.isFirst);
      messenger.showSnackBar(const SnackBar(
          content: Text('Order placed successfully! Track it in My Orders.')));
    } catch (e) {
      if (mounted) setState(() => _loading = false);
      messenger.showSnackBar(SnackBar(content: Text('Could not place order: $e')));
    }
  }

  Widget _field(TextEditingController c, String label,
      {TextInputType? type,
        int lines = 1,
        String? Function(String?)? validator}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        keyboardType: type,
        maxLines: lines,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: validator ??
                (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: shopAppBar(text: 'Checkout'),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('DELIVERY ADDRESS',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 12),
            _field(_name, 'Full name'),
            _field(_phone, 'Mobile number',
                type: TextInputType.phone,
                validator: (v) => (v == null || v.trim().length != 10)
                    ? 'Enter a 10 digit number'
                    : null),
            Row(
              children: [
                Expanded(
                  child: _field(_pincode, 'Pincode',
                      type: TextInputType.number,
                      validator: (v) => (v == null || v.trim().length != 6)
                          ? '6 digits'
                          : null),
                ),
                const SizedBox(width: 12),
                Expanded(child: _field(_city, 'City')),
              ],
            ),
            _field(_line, 'House no, building, street, area', lines: 2),
            const SizedBox(height: 8),
            const Text('PAYMENT',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: const BorderSide(color: brandColor),
              ),
              child: const ListTile(
                leading: Icon(Icons.payments_outlined, color: brandColor),
                title: Text('Cash on Delivery'),
                subtitle: Text('Pay when your order arrives'),
                trailing: Icon(Icons.check_circle, color: brandColor),
              ),
            ),
            Card(
              elevation: 0,
              color: Colors.grey.shade100,
              child: ListTile(
                leading: Icon(Icons.credit_card, color: Colors.grey.shade500),
                title: Text('UPI / Card / Net Banking',
                    style: TextStyle(color: Colors.grey.shade600)),
                subtitle: const Text('Coming soon'),
              ),
            ),
            const SizedBox(height: 12),
            const Text('ORDER SUMMARY',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(children: [
                      const Text('Items total'),
                      const Spacer(),
                      Text(rupees(cart.subtotal)),
                    ]),
                    const SizedBox(height: 6),
                    Row(children: [
                      const Text('Delivery'),
                      const Spacer(),
                      Text(cart.delivery == 0 ? 'FREE' : rupees(cart.delivery)),
                    ]),
                    const Divider(height: 20),
                    Row(children: [
                      const Text('Total to pay',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const Spacer(),
                      Text(rupees(cart.grandTotal),
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: _loading ? null : _placeOrder,
            child: _loading
                ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white))
                : Text('CONFIRM ORDER  •  ${rupees(cart.grandTotal)}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }
}
