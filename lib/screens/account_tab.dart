import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../config/app_config.dart';
import '../providers/cart_provider.dart';
import '../widgets/common_widgets.dart';
import 'orders_screen.dart';

class AccountTab extends StatelessWidget {
  const AccountTab({super.key});

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email ?? '';
    final letter = email.isEmpty ? '?' : email[0].toUpperCase();

    Widget tile(IconData icon, String title, VoidCallback onTap) {
      return ListTile(
        leading: Icon(icon, color: brandColor),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      );
    }

    return Scaffold(
      appBar: shopAppBar(text: 'My Account', showBack: false),
      body: ListView(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: brandColor,
                  child: Text(letter,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Welcome',
                          style: TextStyle(color: Colors.grey)),
                      Text(email,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                tile(
                  Icons.receipt_long_outlined,
                  'My Orders',
                      () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const OrdersScreen()),
                  ),
                ),
                const Divider(height: 1),
                tile(
                  Icons.help_outline,
                  'Help & Support',
                      () => showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Help & Support'),
                      content: const Text('Write to us at\n$supportEmail'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('OK')),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1),
                tile(
                  Icons.info_outline,
                  'About $shopName',
                      () => showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text(shopName),
                      content: const Text(shopTagline),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('OK')),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              icon: const Icon(Icons.logout),
              label: const Text('LOGOUT'),
              onPressed: () {
                context.read<CartProvider>().clear();
                FirebaseAuth.instance.signOut();
              },
            ),
          ),
        ],
      ),
    );
  }
}
