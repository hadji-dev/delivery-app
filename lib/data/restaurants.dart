import '../models/product.dart';
import '../models/restaurant.dart';

// Sample restaurants. Restaurants live in Firestore and are managed by
// the admin in the app; these 4 can be loaded with one button
// (Admin -> Restaurants -> "Load the sample restaurants" / "Reset").
//
// Photos come from TheMealDB (www.themealdb.com), a free food-photo
// database. "/medium" at the end of a link gives a smaller version of
// the photo, which loads faster.
// Every product id must be unique (we use "<restaurant>-<number>").

// Builds the full TheMealDB photo link from its code.
String _photo(String code) =>
    'https://www.themealdb.com/images/media/meals/$code.jpg/medium';

final List<Restaurant> kSampleRestaurants = [
  Restaurant(
    id: 'r1',
    name: 'Pizza Napoli',
    image: _photo('x0lk931587671540'),
    tagline: 'Pizza · Pasta',
    rating: 4.7,
    deliveryTime: '25-35 min',
    menu: [
      Product(id: 'r1-1', name: 'Pizza Margherita', price: 12.0, image: _photo('x0lk931587671540'), category: 'Pizza'),
      Product(id: 'r1-2', name: 'Spaghetti Bolognese', price: 14.0, image: _photo('sutysw1468247559'), category: 'Pasta'),
      Product(id: 'r1-3', name: 'Spaghetti Carbonara', price: 15.0, image: _photo('llcbn01574260722'), category: 'Pasta'),
      Product(id: 'r1-4', name: 'Penne Arrabbiata', price: 13.0, image: _photo('ustsqw1468250014'), category: 'Pasta'),
      Product(id: 'r1-5', name: 'New York Cheesecake', price: 8.0, image: _photo('swttys1511385853'), category: 'Desserts'),
    ],
  ),
  Restaurant(
    id: 'r2',
    name: 'Burger House',
    image: _photo('urzj1d1587670726'),
    tagline: 'Burgers',
    rating: 4.5,
    deliveryTime: '20-30 min',
    menu: [
      Product(id: 'r2-1', name: 'Classic Burger', price: 13.0, image: _photo('44bzep1761848278'), category: 'Burgers'),
      Product(id: 'r2-2', name: 'Double Cheeseburger', price: 17.0, image: _photo('urzj1d1587670726'), category: 'Burgers'),
      Product(id: 'r2-3', name: 'Chicken & Halloumi Burger', price: 15.0, image: _photo('vdwloy1713225718'), category: 'Burgers'),
      Product(id: 'r2-4', name: 'Kofta Burger', price: 14.0, image: _photo('lgmnff1763789847'), category: 'Burgers'),
      Product(id: 'r2-5', name: 'Chocolate Brownie', price: 6.0, image: _photo('yypvst1511386427'), category: 'Desserts'),
    ],
  ),
  Restaurant(
    id: 'r3',
    name: 'Le Sandwich',
    image: _photo('djdg8l1784578885'),
    tagline: 'Sandwiches · Wraps',
    rating: 4.3,
    deliveryTime: '15-25 min',
    menu: [
      Product(id: 'r3-1', name: 'Cuban Sandwich', price: 10.0, image: _photo('djdg8l1784578885'), category: 'Sandwiches'),
      Product(id: 'r3-2', name: 'Crispy Chicken Sandwich', price: 9.0, image: _photo('sbx7n71587673021'), category: 'Sandwiches'),
      Product(id: 'r3-3', name: 'Grilled Cheese Sandwich', price: 7.5, image: _photo('xutquv1505330523'), category: 'Sandwiches'),
      Product(id: 'r3-4', name: 'Chawarma Wrap', price: 9.5, image: _photo('swo87v1763595282'), category: 'Wraps'),
    ],
  ),
  Restaurant(
    id: 'r4',
    name: 'Dar Tounsi',
    image: _photo('1bsv1q1560459826'),
    tagline: 'Traditional Tunisian',
    rating: 4.8,
    deliveryTime: '30-40 min',
    menu: [
      Product(id: 'r4-1', name: 'Chicken Couscous', price: 16.0, image: _photo('qxytrx1511304021'), category: 'Main dishes'),
      Product(id: 'r4-2', name: 'Kafteji', price: 9.0, image: _photo('1bsv1q1560459826'), category: 'Main dishes'),
      Product(id: 'r4-3', name: 'Ojja (Chakchouka)', price: 11.0, image: _photo('gpz67p1560458984'), category: 'Main dishes'),
      Product(id: 'r4-4', name: 'Lablabi', price: 6.0, image: _photo('x2fw9e1560460636'), category: 'Main dishes'),
      Product(id: 'r4-5', name: 'Brik with Tuna & Egg', price: 3.5, image: _photo('2dsltq1560461468'), category: 'Starters'),
      Product(id: 'r4-6', name: 'Tunisian Orange Cake', price: 5.0, image: _photo('y4jpgq1560459207'), category: 'Desserts'),
    ],
  ),
];
