import 'product.dart';

// A restaurant and its menu.
class Restaurant {
  final String id;
  final String name;
  final String emoji;
  final String tagline; // short description, e.g. "Pizza · Pasta"
  final double rating; // out of 5
  final String deliveryTime; // e.g. "25-35 min"
  final List<Product> menu;

  const Restaurant({
    required this.id,
    required this.name,
    required this.emoji,
    required this.tagline,
    required this.rating,
    required this.deliveryTime,
    required this.menu,
  });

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
