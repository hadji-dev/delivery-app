import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../models/restaurant.dart';

// The shopping cart, kept in memory (it is lost if the app is closed).
//
// It extends ChangeNotifier: whenever the cart changes we call
// notifyListeners(), and any widget listening to it rebuilds.
// This is like the "Observer" pattern in Java.
//
// Like real delivery apps, a cart only holds food from ONE restaurant,
// so the driver has a single place to pick up the order.
class Cart extends ChangeNotifier {
  // One shared cart for the whole app (a simple singleton).
  static final Cart instance = Cart._();
  Cart._();

  // product -> quantity
  final Map<Product, int> _items = {};

  // The restaurant the items come from (null when the cart is empty).
  Restaurant? _restaurant;

  Map<Product, int> get items => Map.unmodifiable(_items);
  Restaurant? get restaurant => _restaurant;

  int get count => _items.values.fold(0, (sum, q) => sum + q);

  double get total => _items.entries
      .fold(0.0, (sum, e) => sum + e.key.price * e.value);

  bool get isEmpty => _items.isEmpty;

  int quantityOf(Product p) => _items[p] ?? 0;

  // True if adding food from [r] would mix two restaurants.
  bool isFromOtherRestaurant(Restaurant r) =>
      _restaurant != null && _restaurant!.id != r.id;

  // Add one [p] from restaurant [r].
  // Callers must first check isFromOtherRestaurant() and ask the user
  // (adding from another restaurant empties the cart first).
  void add(Restaurant r, Product p) {
    if (isFromOtherRestaurant(r)) _items.clear();
    _restaurant = r;
    _items[p] = (_items[p] ?? 0) + 1;
    notifyListeners();
  }

  void removeOne(Product p) {
    final q = _items[p];
    if (q == null) return;
    if (q <= 1) {
      _items.remove(p);
    } else {
      _items[p] = q - 1;
    }
    if (_items.isEmpty) _restaurant = null;
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _restaurant = null;
    notifyListeners();
  }
}
