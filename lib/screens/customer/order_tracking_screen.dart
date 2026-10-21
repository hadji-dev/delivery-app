import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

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
              Expanded(child: _buildMap(o)),
              // Details on the bottom half.
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    StatusSteps(o.status),
                    const Divider(height: 24),
                    if (o.restaurantName.isNotEmpty)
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

  Widget _buildMap(DeliveryOrder o) {
    // Before the driver shares a position, show a message instead of
    // an empty map (unless we at least know the delivery point).
    if (!o.hasDriverLocation && !o.hasCustomerLocation) {
      return Container(
        color: Colors.grey.shade200,
        alignment: Alignment.center,
        child: Text(
          o.status == OrderStatus.pending
              ? 'Waiting for a driver to accept your order…'
              : 'Waiting for the driver\'s location…',
        ),
      );
    }
    return OrderMap(
      driver: o.hasDriverLocation ? LatLng(o.driverLat!, o.driverLng!) : null,
      customer:
          o.hasCustomerLocation ? LatLng(o.customerLat!, o.customerLng!) : null,
    );
  }
}
