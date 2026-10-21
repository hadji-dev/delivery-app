import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/cart.dart';
import '../../services/location_service.dart';
import '../../services/order_service.dart';

// Shows the cart, lets the customer change quantities, enter an address
// and place the order.
class CartTab extends StatefulWidget {
  final AppUser customer;
  final VoidCallback onOrderPlaced;

  const CartTab(
      {super.key, required this.customer, required this.onOrderPlaced});

  @override
  State<CartTab> createState() => _CartTabState();
}

class _CartTabState extends State<CartTab> {
  final _address = TextEditingController();
  bool _placing = false;

  Future<void> _placeOrder() async {
    final messenger = ScaffoldMessenger.of(context);
    if (_address.text.trim().isEmpty) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Please enter a delivery address.')));
      return;
    }
    setState(() => _placing = true);
    try {
      // Also save the phone's GPS position so the driver sees it on a map.
      // If GPS is unavailable, the order is still placed (address only).
      final pos = await LocationService.currentPosition();
      await OrderService.placeOrder(
        customer: widget.customer,
        cart: Cart.instance,
        address: _address.text.trim(),
        lat: pos?.latitude,
        lng: pos?.longitude,
      );
      Cart.instance.clear();
      _address.clear();
      messenger.showSnackBar(
          const SnackBar(content: Text('Order placed! 🎉')));
      widget.onOrderPlaced();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Error: $e')));
    }
    if (mounted) setState(() => _placing = false);
  }

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild this tab whenever the cart changes.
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
        final entries = cart.items.entries.toList();
        final restaurant = cart.restaurant!;
        return Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  // Which restaurant this cart is from.
                  ListTile(
                    leading: Text(restaurant.emoji,
                        style: const TextStyle(fontSize: 28)),
                    title: Text(restaurant.name,
                        style: Theme.of(context).textTheme.titleMedium),
                    subtitle: Text('Delivery in ${restaurant.deliveryTime}'),
                  ),
                  const Divider(height: 1),
                  for (final e in entries)
                    ListTile(
                      leading: Text(e.key.emoji,
                          style: const TextStyle(fontSize: 28)),
                      title: Text(e.key.name),
                      subtitle: Text(
                          '${(e.key.price * e.value).toStringAsFixed(2)} TND'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () => cart.removeOne(e.key)),
                          Text('${e.value}',
                              style: const TextStyle(fontSize: 16)),
                          IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () => cart.add(restaurant, e.key)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            // Bottom panel: address + total + order button
            Material(
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _address,
                      decoration: const InputDecoration(
                        labelText: 'Delivery address',
                        prefixIcon: Icon(Icons.location_on),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text('Total: ${cart.total.toStringAsFixed(2)} TND',
                            style: Theme.of(context).textTheme.titleMedium),
                        const Spacer(),
                        FilledButton.icon(
                          onPressed: _placing ? null : _placeOrder,
                          icon: _placing
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2))
                              : const Icon(Icons.check),
                          label: const Text('Place order'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
