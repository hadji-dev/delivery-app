import 'package:cloud_firestore/cloud_firestore.dart';

import 'product.dart';

// A restaurant and its menu, stored in the Firestore "restaurants"
// collection (one document per restaurant, the dishes in a "menu" list).
// The admin adds and deletes them from the app.
class Restaurant {
  final String id;
  final String name;
  // Photo: a web link (https://...) or a photo from the admin's phone
  // stored as text (base64). Shown with the AppImage widget.
  final String image;
  final String tagline; // short description, e.g. "Pizza · Pasta"
  final double rating; // out of 5
  final String deliveryTime; // e.g. "25-35 min"
  final List<Product> menu;

  const Restaurant({
    required this.id,
    required this.name,
    required this.image,
    required this.tagline,
    required this.rating,
    required this.deliveryTime,
    required this.menu,
  });

  factory Restaurant.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawMenu = (data['menu'] as List?) ?? [];
    return Restaurant(
      id: doc.id,
      name: data['name'] ?? '',
      image: data['image'] ?? '',
      tagline: data['tagline'] ?? '',
      rating: (data['rating'] ?? 0).toDouble(),
      deliveryTime: data['deliveryTime'] ?? '',
      menu: rawMenu
          .map((m) => Product.fromMap(Map<String, dynamic>.from(m)))
          .toList(),
    );
  }

  // The fields saved in Firestore (the id is the document's name).
  Map<String, dynamic> toMap() => {
        'name': name,
        'image': image,
        'tagline': tagline,
        'rating': rating,
        'deliveryTime': deliveryTime,
        'menu': menu.map((p) => p.toMap()).toList(),
      };

  // The menu's categories, in the order they first appear in the menu.
  // e.g. ["Pizza", "Pasta", "Drinks"]
  List<String> get categories {
    final result = <String>[];
    for (final p in menu) {
      if (!result.contains(p.category)) result.add(p.category);
    }
    return result;
  }

  // All dishes of one category.
  List<Product> itemsIn(String category) =>
      menu.where((p) => p.category == category).toList();
}
