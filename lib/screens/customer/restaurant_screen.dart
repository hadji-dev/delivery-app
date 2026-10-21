import 'package:flutter/material.dart';

import '../../models/product.dart';
import '../../models/restaurant.dart';
import '../../services/cart.dart';

// The menu of one restaurant, grouped by category
// (Pizza, Pasta, Drinks...). Each dish has + / - buttons.
// A "View cart" bar appears at the bottom once something is in the cart.
class RestaurantScreen extends StatelessWidget {
  final Restaurant restaurant;
  const RestaurantScreen({super.key, required this.restaurant});

  // Add a dish. If the cart has food from another restaurant, ask first.
  Future<void> _add(BuildContext context, Product p) async {
    final cart = Cart.instance;
    if (cart.isFromOtherRestaurant(restaurant)) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Start a new cart?'),
          content: Text(
              'Your cart has food from ${cart.restaurant!.name}. '
              'You can only order from one restaurant at a time.\n\n'
              'Empty the cart and add this dish?'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('New cart')),
          ],
        ),
      );
      if (ok != true) return;
    }
    cart.add(restaurant, p);
  }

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
                  quantity: Cart.instance.quantityOf(p),
                  onAdd: () => _add(context, p),
                  onRemove: () => Cart.instance.removeOne(p),
                ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: Cart.instance,
        builder: (context, _) {
          final cart = Cart.instance;
          // Only show the bar when the cart has food from THIS restaurant.
          if (cart.isEmpty || cart.restaurant?.id != restaurant.id) {
            return const SizedBox.shrink();
          }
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

// Top of the menu: logo, name, tagline, rating and delivery time.
class _Header extends StatelessWidget {
  final Restaurant r;
  const _Header(this.r);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.primaryContainer,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      child: Column(
        children: [
          Text(r.emoji, style: const TextStyle(fontSize: 56)),
          const SizedBox(height: 4),
          Text(r.name, style: Theme.of(context).textTheme.headlineSmall),
          Text(r.tagline),
          const SizedBox(height: 6),
          Text('⭐ ${r.rating.toStringAsFixed(1)}   ·   🕒 ${r.deliveryTime}'),
        ],
      ),
    );
  }
}

// One dish: emoji, name, price, and either an "add" button or - qty +.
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
      leading: Text(product.emoji, style: const TextStyle(fontSize: 32)),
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
