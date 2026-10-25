import 'package:flutter/material.dart';

import '../../models/product.dart';
import '../../models/restaurant.dart';
import '../../services/cart.dart';
import '../../widgets/app_image.dart';

// The menu of one restaurant, grouped by category
// (Pizza, Pasta, Drinks...). Each dish has + / - buttons.
// A "View cart" bar appears at the bottom once this restaurant's cart
// has something in it. Carts from other restaurants are kept as well.
class RestaurantScreen extends StatelessWidget {
  final Restaurant restaurant;
  const RestaurantScreen({super.key, required this.restaurant});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(restaurant.name)),
      // Rebuild when the cart changes so the quantities stay up to date.
      body: ListenableBuilder(
        listenable: Cart.instance,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            _Header(restaurant),
            if (restaurant.menu.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Text('No dishes on the menu yet.',
                    textAlign: TextAlign.center),
              ),
            // One section per category: a title, then its dishes.
            for (final category in restaurant.categories) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
                child: Text(category,
                    style: Theme.of(context).textTheme.titleLarge),
              ),
              for (final p in restaurant.itemsIn(category))
                _DishTile(
                  product: p,
                  quantity: Cart.instance.quantityOf(restaurant, p),
                  onAdd: () => Cart.instance.add(restaurant, p),
                  onRemove: () => Cart.instance.removeOne(restaurant, p),
                ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: Cart.instance,
        builder: (context, _) {
          // Only show the bar when THIS restaurant's cart has something.
          final cart = Cart.instance.cartFor(restaurant);
          if (cart == null) return const SizedBox.shrink();
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: FilledButton(
                style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16)),
                // Close this screen and tell the list to open the Cart tab.
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  'View cart · ${cart.count} item${cart.count == 1 ? '' : 's'}'
                  ' · ${cart.total.toStringAsFixed(2)} TND',
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// Top of the menu: big photo, then name, tagline, rating and delivery time.
class _Header extends StatelessWidget {
  final Restaurant r;
  const _Header(this.r);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppImage(r.image, width: double.infinity, height: 200, radius: 0),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            children: [
              Text(r.name, style: Theme.of(context).textTheme.headlineSmall),
              Text(r.tagline),
              const SizedBox(height: 6),
              Text(
                  '⭐ ${r.rating.toStringAsFixed(1)}   ·   🕒 ${r.deliveryTime}'),
            ],
          ),
        ),
      ],
    );
  }
}

// One dish: photo, name, price, and either an "add" button or - qty +.
class _DishTile extends StatelessWidget {
  final Product product;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  const _DishTile({
    required this.product,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      minLeadingWidth: 72,
      leading: AppImage(product.image, width: 72, height: 72),
      title: Text(product.name),
      subtitle: Text('${product.price.toStringAsFixed(2)} TND'),
      trailing: quantity == 0
          ? IconButton.filledTonal(
              icon: const Icon(Icons.add), onPressed: onAdd)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: onRemove),
                Text('$quantity', style: const TextStyle(fontSize: 16)),
                IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: onAdd),
              ],
            ),
    );
  }
}
