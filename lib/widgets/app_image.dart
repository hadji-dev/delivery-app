import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

// Shows a restaurant or dish photo. The photo text can be:
//  - a web link ("https://...")  -> downloaded from the internet
//  - a photo picked by the admin, stored as base64 text in Firestore
//  - empty                       -> a grey box with a food icon
class AppImage extends StatelessWidget {
  final String image;
  final double width;
  final double height;
  final double radius; // rounded corners

  const AppImage(
    this.image, {
    super.key,
    required this.width,
    required this.height,
    this.radius = 12,
  });

  // Decoding base64 is a bit slow, so we remember decoded photos.
  static final Map<String, Uint8List> _decoded = {};

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(width: width, height: height, child: _buildImage()),
    );
  }

  Widget _buildImage() {
    if (image.isEmpty) return _placeholder();

    if (image.startsWith('http')) {
      return Image.network(
        image,
        fit: BoxFit.cover,
        // While downloading: a light grey box.
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : Container(color: Colors.grey.shade200),
        // No internet / broken link: the placeholder.
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }

    try {
      final bytes = _decoded.putIfAbsent(image, () => base64Decode(image));
      return Image.memory(bytes,
          fit: BoxFit.cover, errorBuilder: (_, _, _) => _placeholder());
    } catch (_) {
      return _placeholder(); // not valid base64
    }
  }

  Widget _placeholder() => Container(
        color: Colors.grey.shade200,
        alignment: Alignment.center,
        child: Icon(Icons.restaurant, color: Colors.grey.shade500),
      );
}
