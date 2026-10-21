import 'package:flutter/foundation.dart';

import '../models/product.dart';

// The shopping cart, kept in memory (it is lost if the app is closed).
//
// It extends ChangeNotifier: whenever the cart changes we call
// notifyListeners(), and any widget listening to it rebuilds.
// This is like the "Observer" pattern in Java.
class Cart extends ChangeNotifier {
  // One shared cart for the whole app (a simple singleton).
  static final Cart instance = Cart._();
  Cart._();

  // product -> quantity
  final Map<Product, int> _items = {};

  Map<Product, int> get items => Map.unmodifiable(_items);

  int get count => _items.values.fold(0, (sum, q) => sum + q);

  double get total => _items.entries
      .fold(0.0, (sum, e) => sum + e.key.price * e.value);

  bool get isEmpty => _items.isEmpty;

  void add(Product p) {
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
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
