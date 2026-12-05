import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import '../models/product.dart';
import '../widgets/product_image.dart';

// Add a new product, or edit one if `product` is given
class AdminProductForm extends StatefulWidget {
  final Product? product;
  const AdminProductForm({super.key, this.product});

  @override
  State<AdminProductForm> createState() => _AdminProductFormState();
}

class _AdminProductFormState extends State<AdminProductForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _desc;
  String _image = ''; // base64 text of the picked photo (or old link)
  bool _saving = false;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _name = TextEditingController(text: p?.name ?? '');
    _price = TextEditingController(
        text: p == null ? '' : p.price.toStringAsFixed(0));
    _desc = TextEditingController(text: p?.description ?? '');
    _image = p?.imageUrl ?? '';
  }

  Future<void> _pick(ImageSource source) async {
    final x = await ImagePicker().pickImage(
      source: source,
      maxWidth: 600, // shrink so it fits in Firestore
      maxHeight: 600,
      imageQuality: 70,
    );
    if (x == null) return;
    final bytes = await x.readAsBytes();
    setState(() => _image = base64Encode(bytes));
  }

  void _showPickOptions() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(context);
                _pick(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(context);
                _pick(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_image.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please pick an image')));
      return;
    }
    // Firestore allows about 1 MB per product
    if (_image.length > 900000) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Image is too large. Pick a smaller photo.')));
      return;
    }

    setState(() => _saving = true);

    final data = {
      'name': _name.text.trim(),
      'price': double.parse(_price.text.trim()),
      'description': _desc.text.trim(),
      'imageUrl': _image, // same field name, so nothing else changes
    };

    try {
      final col = FirebaseFirestore.instance.collection('products');
      if (_isEdit) {
        await col.doc(widget.product!.id).update(data);
      } else {
        await col.add(data);
      }
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_isEdit ? 'Product updated' : 'Product added')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit T-Shirt' : 'Add T-Shirt')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _showPickOptions,
                child: Container(
                  height: 220,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _image.isEmpty
                      ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_photo_alternate, size: 56),
                      SizedBox(height: 8),
                      Text('Tap to pick image'),
                    ],
                  )
                      : ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: ProductImage(_image,
                        width: double.infinity, height: 220),
                  ),
                ),
              ),
              if (_image.isNotEmpty)
                TextButton.icon(
                  onPressed: _showPickOptions,
                  icon: const Icon(Icons.edit),
                  label: const Text('Change image'),
                ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                    labelText: 'T-shirt name', border: OutlineInputBorder()),
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Enter name' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _price,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Price (₹)', border: OutlineInputBorder()),
                validator: (v) => double.tryParse(v ?? '') == null
                    ? 'Enter a valid price'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _desc,
                maxLines: 3,
                decoration: const InputDecoration(
                    labelText: 'Description (sizes, fabric...)',
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving
                      ? 'Saving...'
                      : (_isEdit ? 'Update Product' : 'Save Product')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
