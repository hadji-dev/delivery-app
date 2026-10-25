import 'dart:convert';

import 'package:image_picker/image_picker.dart';

// Lets the admin pick a photo from the phone's gallery.
//
// Normally photos go in Firebase Storage, but Storage needs the paid
// Firebase plan. So instead we shrink the photo a lot (max 500 px,
// lower quality -> usually 20-60 KB) and save it as text ("base64")
// directly inside the Firestore document.
class ImageService {
  static const _maxBytes = 200 * 1024; // keep Firestore documents small

  // Returns the photo as base64 text, or null if the admin cancelled.
  // Throws a readable message if the photo is still too big.
  static Future<String?> pickFromGallery() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 500,
      maxHeight: 500,
      imageQuality: 60, // JPEG quality (0-100)
    );
    if (file == null) return null; // cancelled

    final bytes = await file.readAsBytes();
    if (bytes.length > _maxBytes) {
      throw 'This photo is too big. Please choose another one.';
    }
    return base64Encode(bytes);
  }
}
