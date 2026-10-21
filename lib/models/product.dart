// A dish the customer can buy, e.g. "Pizza Margherita".
class Product {
  final String id; // must be unique across ALL restaurants
  final String name;
  final double price;
  final String emoji; // used as a simple "picture" so we need no image files
  final String category; // e.g. "Pizza", "Burgers", "Drinks"

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.emoji,
    required this.category,
  });
}
