import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../widgets/common_widgets.dart';
import 'product_list_screen.dart';

class CategoriesTab extends StatelessWidget {
  const CategoriesTab({super.key});

  Widget _tile(BuildContext context, String name, IconData icon, String? cat) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: Colors.pink.shade50,
          child: Icon(icon, color: brandColor),
        ),
        title: Text(name,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProductListScreen(category: cat)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: shopAppBar(text: 'Categories', showBack: false),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _tile(context, 'All T-shirts', Icons.apps, null),
          ...shopCategories.map((c) => _tile(context, c.name, c.icon, c.name)),
        ],
      ),
    );
  }
}
