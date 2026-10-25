import 'package:flutter/material.dart';

import '../../models/order.dart';
import '../../services/order_service.dart';
import '../../widgets/order_map.dart';
import '../../widgets/status_widgets.dart';

// Live view of one order: status steps + map with the driver's position.
// Everything updates by itself thanks to the Firestore stream.
class OrderTrackingScreen extends StatelessWidget {
  final String orderId;
  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Track order')),
      body: StreamBuilder<DeliveryOrder>(
        stream: OrderService.watchOrder(orderId),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final o = snap.data!;
          return Column(
            children: [
              // Map takes the top half of the screen.
              Expanded(child: OrderMap.forOrder(o)),
              // Details on the bottom half.
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    StatusSteps(o.status),
                    const Divider(height: 24),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.restaurant),
                      title: Text(o.restaurantName),
                    ),
                    if (o.driverName != null)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.delivery_dining),
                        title: Text('Driver: ${o.driverName}'),
                      ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.location_on),
                      title: Text(o.address),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.receipt),
                      title: Text(o.itemsSummary),
                      trailing: Text('${o.total.toStringAsFixed(2)} TND'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
