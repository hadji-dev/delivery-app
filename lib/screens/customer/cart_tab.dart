import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/cart.dart';
import '../../services/order_service.dart';
import '../../widgets/app_image.dart';
import 'location_picker_screen.dart';

// Shows:
//  1. the saved delivery location (with a "Change" button that opens the map)
//  2. one card per restaurant cart, each with its own "Order" button
//  3. an "Order all" button when there are several carts
class CartTab extends StatefulWidget {
  final AppUser customer; // always the latest profile (comes from a stream)
  final VoidCallback onOrderPlaced;

  const CartTab(
      {super.key, required this.customer, required this.onOrderPlaced});

  @override
  State<CartTab> createState() => _CartTabState();
}

class _CartTabState extends State<CartTab> {
  bool _placing = false;

  void _pickLocation() {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => LocationPickerScreen(customer: widget.customer)),
    );
  }

  // Place one order per cart in [carts].
  Future<void> _order(List<RestaurantCart> carts) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!widget.customer.hasDeliveryLocation) {
      messenger.showSnackBar(const SnackBar(
          content: Text('Please choose your delivery location first.')));
      _pickLocation();
      return;
    }
    setState(() => _placing = true);
    try {
      for (final cart in carts) {
        await OrderService.placeOrder(customer: widget.customer, cart: cart);
        Cart.instance.removeCart(cart.restaurant);
      }
      messenger.showSnackBar(SnackBar(
          content: Text(carts.length == 1
              ? 'Order placed! 🎉'
              : '${carts.length} orders placed! 🎉')));
      // Go to "My Orders" once every cart has been ordered.
      if (Cart.instance.isEmpty) widget.onOrderPlaced();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Error: $e')));
    }
    if (mounted) setState(() => _placing = false);
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild this tab whenever a cart changes.
    return ListenableBuilder(
      listenable: Cart.instance,
      builder: (context, _) {
        final cart = Cart.instance;
        if (cart.isEmpty) {
          return const Center(
            child: Text(
                'Your cart is empty.\nPick a restaurant and add some food!',
                textAlign: TextAlign.center),
          );
        }
        final carts = cart.carts;
        return Column(
          // stretch: the "Order all" bar at the bottom takes the full width
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 8),
                children: [
                  _DeliveryLocationCard(
                    customer: widget.customer,
                    onChange: _pickLocation,
                  ),
                  for (final c in carts)
                    _RestaurantCartCard(
                      cart: c,
                      busy: _placing,
                      onOrder: () => _order([c]),
                    ),
                ],
              ),
            ),
            // With several carts, offer to order them all at once.
            if (carts.length > 1)
              Material(
                elevation: 8,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16)),
                      onPressed: _placing ? null : () => _order(carts),
                      child: Text('Order all ${carts.length} carts · '
                          '${cart.total.toStringAsFixed(2)} TND'),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// "Deliver to: <address>   [Change]"  or  "[Choose on map]" if none yet.
class _DeliveryLocationCard extends StatelessWidget {
  final AppUser customer;
  final VoidCallback onChange;

  const _DeliveryLocationCard({required this.customer, required this.onChange});

  @override
  Widget build(BuildContext context) {
    final has = customer.hasDeliveryLocation;
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: ListTile(
        leading: Icon(Icons.location_on,
            color: has ? Colors.red : Colors.grey),
        title: const Text('Deliver to'),
        subtitle: Text(has
            ? customer.deliveryAddress ?? 'Pinned location'
            : 'No delivery location yet'),
        trailing: has
            ? TextButton(onPressed: onChange, child: const Text('Change'))
            : FilledButton(
                onPressed: onChange, child: const Text('Choose on map')),
      ),
    );
  }
}

// One restaurant's cart: its dishes with - / + and an "Order" button.
class _RestaurantCartCard extends StatelessWidget {
  final RestaurantCart cart;
  final bool busy;
  final VoidCallback onOrder;

  const _RestaurantCartCard(
      {required this.cart, required this.busy, required this.onOrder});

  @override
  Widget build(BuildContext context) {
    final r = cart.restaurant;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          children: [
            // Header: restaurant + delete-cart button
            ListTile(
              leading: AppImage(r.image, width: 48, height: 48, radius: 8),
              title: Text(r.name,
                  style: Theme.of(context).textTheme.titleMedium),
              subtitle: Text('Delivery in ${r.deliveryTime}'),
              trailing: IconButton(
                tooltip: 'Remove this cart',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => Cart.instance.removeCart(r),
              ),
            ),
            const Divider(height: 1),
            for (final e in cart.items.entries)
              ListTile(
                dense: true,
                title: Text(e.key.name),
                subtitle: Text(
                    '${(e.key.price * e.value).toStringAsFixed(2)} TND'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () => Cart.instance.removeOne(r, e.key)),
                    Text('${e.value}', style: const TextStyle(fontSize: 16)),
                    IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () => Cart.instance.add(r, e.key)),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text('Total: ${cart.total.toStringAsFixed(2)} TND',
                      style: Theme.of(context).textTheme.titleMedium),
                  const Spacer(),
                  FilledButton.tonalIcon(
                    onPressed: busy ? null : onOrder,
                    icon: const Icon(Icons.check),
                    label: const Text('Order'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
