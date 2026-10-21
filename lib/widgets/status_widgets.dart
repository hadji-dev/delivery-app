import 'package:flutter/material.dart';

import '../models/order.dart';

// Colour for each order status.
Color statusColor(String status) {
  switch (status) {
    case OrderStatus.pending:
      return Colors.orange;
    case OrderStatus.accepted:
      return Colors.blue;
    case OrderStatus.pickedUp:
      return Colors.indigo;
    case OrderStatus.onTheWay:
      return Colors.purple;
    case OrderStatus.delivered:
      return Colors.green;
    default:
      return Colors.grey;
  }
}

// A small coloured label, e.g. [ On the way ].
class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        OrderStatus.label(status),
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}

// A row of steps showing how far the order has progressed.
//   ● Pending ─ ● Accepted ─ ○ Picked up ─ ...
class StatusSteps extends StatelessWidget {
  final String status;
  const StatusSteps(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final current = OrderStatus.all.indexOf(status);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < OrderStatus.all.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Icon(
                  i <= current
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: i <= current ? Colors.green : Colors.grey,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  OrderStatus.label(OrderStatus.all[i]),
                  style: TextStyle(
                    fontWeight:
                        i == current ? FontWeight.bold : FontWeight.normal,
                    color: i <= current ? null : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
