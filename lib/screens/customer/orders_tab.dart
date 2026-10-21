import 'package:flutter/material.dart';

import '../../models/order.dart';
import '../../services/auth_service.dart';
import '../../services/order_service.dart';
import '../../widgets/status_widgets.dart';
import 'order_tracking_screen.dart';

// The customer's order history. Updates live when a driver changes
// the status.
class OrdersTab extends StatelessWidget {
  final AppUser customer;
  const OrdersTab({super.key, required this.customer});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<DeliveryOrder>>(
      stream: OrderService.customerOrders(customer.uid),
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(child: Text('Error: ${snap.error}'));
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final orders = snap.data!;
        if (orders.isEmpty) {
          return const Center(child: Text('No orders yet.'));
        }
        return ListView.builder(
          itemCount: orders.length,
          itemBuilder: (context, i) {
            final o = orders[i];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                title: Text(
                    o.restaurantName.isEmpty ? 'Order' : o.restaurantName),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o.itemsSummary,
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        StatusChip(o.status),
                        const Spacer(),
                        Text('${o.total.toStringAsFixed(2)} TND'),
                      ],
                    ),
                  ],
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => OrderTrackingScreen(orderId: o.id)),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
