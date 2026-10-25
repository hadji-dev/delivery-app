import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../models/restaurant.dart';

// The dishes chosen from ONE restaurant.
// Each one becomes its own order (one restaurant = one pickup for the
// driver).
class RestaurantCart {
  final Restaurant restaurant;
  final Map<Product, int> items = {}; // product -> quantity

  RestaurantCart(this.restaurant);

  int get count => items.values.fold(0, (sum, q) => sum + q);

  double get total =>
      items.entries.fold(0.0, (sum, e) => sum + e.key.price * e.value);
}

// All the customer's carts, kept in memory (lost if the app is closed).
// The customer can fill carts from several restaurants at the same time.
//
// It extends ChangeNotifier: whenever a cart changes we call
// notifyListeners(), and any widget listening to it rebuilds.
// This is like the "Observer" pattern in Java.
class Cart extends ChangeNotifier {
  // One shared object for the whole app (a simple singleton).
  static final Cart instance = Cart._();
  Cart._();

  // restaurant id -> that restaurant's cart (kept in the order added)
  final Map<String, RestaurantCart> _carts = {};

  List<RestaurantCart> get carts => _carts.values.toList();

  bool get isEmpty => _carts.isEmpty;

  // Total number of dishes in all carts (for the badge on the Cart tab).
  int get count => _carts.values.fold(0, (sum, c) => sum + c.count);

  // Total price of all carts.
  double get total => _carts.values.fold(0.0, (sum, c) => sum + c.total);

  RestaurantCart? cartFor(Restaurant r) => _carts[r.id];

  int quantityOf(Restaurant r, Product p) => _carts[r.id]?.items[p] ?? 0;

  void add(Restaurant r, Product p) {
    // Create this restaurant's cart the first time.
    final cart = _carts.putIfAbsent(r.id, () => RestaurantCart(r));
    cart.items[p] = (cart.items[p] ?? 0) + 1;
    notifyListeners();
  }

  void removeOne(Restaurant r, Product p) {
    final cart = _carts[r.id];
    final q = cart?.items[p];
    if (cart == null || q == null) return;
    if (q <= 1) {
      cart.items.remove(p);
    } else {
      cart.items[p] = q - 1;
    }
    // Remove the restaurant's cart when it becomes empty.
    if (cart.items.isEmpty) _carts.remove(r.id);
    notifyListeners();
  }

  // Remove one restaurant's whole cart (e.g. after ordering it).
  void removeCart(Restaurant r) {
    _carts.remove(r.id);
    notifyListeners();
  }

  void clear() {
    _carts.clear();
    notifyListeners();
  }
}
