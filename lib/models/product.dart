// A product the customer can buy.
// To keep the app simple, the product list is hard-coded here
// instead of being stored in Firestore.
class Product {
  final String id;
  final String name;
  final double price;
  final String emoji; // used as a simple "picture" so we need no image files

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.emoji,
  });
}

// The catalogue shown on the customer's home screen.
const List<Product> kProducts = [
  Product(id: 'p1', name: 'Pizza Margherita', price: 9.50, emoji: '🍕'),
  Product(id: 'p2', name: 'Cheeseburger', price: 7.00, emoji: '🍔'),
  Product(id: 'p3', name: 'French Fries', price: 3.00, emoji: '🍟'),
  Product(id: 'p4', name: 'Chicken Tacos', price: 8.00, emoji: '🌮'),
  Product(id: 'p5', name: 'Caesar Salad', price: 6.50, emoji: '🥗'),
  Product(id: 'p6', name: 'Sushi Box', price: 12.00, emoji: '🍣'),
  Product(id: 'p7', name: 'Orange Juice', price: 2.50, emoji: '🧃'),
  Product(id: 'p8', name: 'Chocolate Cake', price: 4.50, emoji: '🍰'),
];
