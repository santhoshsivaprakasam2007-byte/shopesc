import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

// Shows a product image whether it is a web link (http...) or a
// picked photo saved as base64 text.
class ProductImage extends StatefulWidget {
  final String data;
  final double? width;
  final double? height;
  final BoxFit fit;

  const ProductImage(
      this.data, {
        super.key,
        this.width,
        this.height,
        this.fit = BoxFit.cover,
      });

  @override
  State<ProductImage> createState() => _ProductImageState();
}

class _ProductImageState extends State<ProductImage> {
  Uint8List? _bytes;

  bool get _isUrl => widget.data.startsWith('http');

  @override
  void initState() {
    super.initState();
    _decode();
  }

  @override
  void didUpdateWidget(covariant ProductImage old) {
    super.didUpdateWidget(old);
    if (old.data != widget.data) _decode();
  }

  void _decode() {
    if (_isUrl || widget.data.isEmpty) {
      _bytes = null;
      return;
    }
    try {
      _bytes = base64Decode(widget.data);
    } catch (_) {
      _bytes = null;
    }
  }

  Widget get _placeholder => Container(
    width: widget.width,
    height: widget.height,
    color: Colors.grey.shade200,
    child: const Center(child: Icon(Icons.image_not_supported, size: 36)),
  );

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) return _placeholder;

    if (_isUrl) {
      return Image.network(
        widget.data,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        errorBuilder: (_, __, ___) => _placeholder,
      );
    }

    if (_bytes == null) return _placeholder;

    return Image.memory(
      _bytes!,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) => _placeholder,
    );
  }
}
