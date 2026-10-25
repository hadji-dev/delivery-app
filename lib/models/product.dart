// A dish the customer can buy, e.g. "Pizza Margherita".
// Dishes are stored inside their restaurant's document in Firestore.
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

  factory Product.fromMap(Map<String, dynamic> m) => Product(
        id: m['id'] ?? '',
        name: m['name'] ?? '',
        price: (m['price'] ?? 0).toDouble(),
        emoji: m['emoji'] ?? '🍽️',
        category: m['category'] ?? 'Other',
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'price': price,
        'emoji': emoji,
        'category': category,
      };

  // Two products are "equal" when they have the same id (like overriding
  // equals()/hashCode() in Java). The cart uses products as map keys, and
  // Firestore gives us brand-new objects every time the data reloads.
  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
