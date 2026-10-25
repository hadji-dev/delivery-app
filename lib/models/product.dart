// A dish the customer can buy, e.g. "Pizza Margherita".
// Dishes are stored inside their restaurant's document in Firestore.
class Product {
  final String id; // must be unique across ALL restaurants
  final String name;
  final double price;
  // Photo: a web link (https://...) or a photo from the admin's phone
  // stored as text (base64). Shown with the AppImage widget.
  final String image;
  final String category; // e.g. "Pizza", "Burgers", "Drinks"

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    required this.category,
  });

  factory Product.fromMap(Map<String, dynamic> m) => Product(
        id: m['id'] ?? '',
        name: m['name'] ?? '',
        price: (m['price'] ?? 0).toDouble(),
        image: m['image'] ?? '',
        category: m['category'] ?? 'Other',
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'price': price,
        'image': image,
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
