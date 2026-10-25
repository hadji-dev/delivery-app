import 'package:flutter/material.dart';

import '../../models/order.dart';
import '../../services/auth_service.dart';
import '../../services/order_service.dart';
import '../../widgets/status_widgets.dart';
import '../profile_screen.dart';
import 'driver_order_screen.dart';

// Driver home: two tabs
//   "Available"     -> orders waiting for a driver (can accept)
//   "My deliveries" -> orders this driver accepted
class DriverHomeScreen extends StatelessWidget {
  final AppUser driver;
  const DriverHomeScreen({super.key, required this.driver});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Driver: ${driver.name}'),
          actions: [
            IconButton(
              tooltip: 'My profile',
              icon: const Icon(Icons.account_circle),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProfileScreen(user: driver)),
              ),
            ),
          ],
          bottom: const TabBar(tabs: [
            Tab(icon: Icon(Icons.inbox), text: 'Available'),
            Tab(icon: Icon(Icons.delivery_dining), text: 'My deliveries'),
          ]),
        ),
        body: TabBarView(children: [
          _AvailableOrders(driver: driver),
          _MyDeliveries(driver: driver),
        ]),
      ),
    );
  }
}

void _openOrder(BuildContext context, AppUser driver, String orderId) {
  Navigator.push(
    context,
    MaterialPageRoute(
        builder: (_) => DriverOrderScreen(driver: driver, orderId: orderId)),
  );
}

class _AvailableOrders extends StatelessWidget {
  final AppUser driver;
  const _AvailableOrders({required this.driver});

  Future<void> _accept(BuildContext context, DeliveryOrder o) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final ok = await OrderService.acceptOrder(o.id, driver);
      if (!ok) {
        messenger.showSnackBar(const SnackBar(
            content: Text('Sorry, another driver already took this order.')));
        return;
      }
      // Go straight to the delivery screen.
      if (context.mounted) _openOrder(context, driver, o.id);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<DeliveryOrder>>(
      stream: OrderService.availableOrders(),
      builder: (context, snap) {
        if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final orders = snap.data!;
        if (orders.isEmpty) {
          return const Center(child: Text('No orders waiting right now.'));
        }
        return ListView.builder(
          itemCount: orders.length,
          itemBuilder: (context, i) {
            final o = orders[i];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o.customerName,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    if (o.restaurantName.isNotEmpty)
                      Text('🍽️ Pick up at: ${o.restaurantName}'),
                    Text('📍 Deliver to: ${o.address}'),
                    Text('🧾 ${o.itemsSummary}'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text('${o.total.toStringAsFixed(2)} TND',
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        const Spacer(),
                        FilledButton(
                          onPressed: () => _accept(context, o),
                          child: const Text('Accept'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _MyDeliveries extends StatelessWidget {
  final AppUser driver;
  const _MyDeliveries({required this.driver});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<DeliveryOrder>>(
      stream: OrderService.driverOrders(driver.uid),
      builder: (context, snap) {
        if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final orders = snap.data!;
        if (orders.isEmpty) {
          return const Center(
              child: Text('You haven\'t accepted any orders yet.'));
        }
        return ListView.builder(
          itemCount: orders.length,
          itemBuilder: (context, i) {
            final o = orders[i];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                title: Text(o.restaurantName.isEmpty
                    ? o.customerName
                    : '${o.restaurantName} → ${o.customerName}'),
                // Address, then the status chip under it
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('📍 ${o.address}'),
                    const SizedBox(height: 6),
                    StatusChip(o.status),
                  ],
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openOrder(context, driver, o.id),
              ),
            );
          },
        );
      },
    );
  }
}
