import 'package:cloud_firestore/cloud_firestore.dart';

// The possible states of an order, in the order they happen.
// The string values are what we store in Firestore.
class OrderStatus {
  static const pending = 'pending'; // placed, waiting for a driver
  static const accepted = 'accepted'; // a driver took it
  static const pickedUp = 'picked_up'; // driver has the food
  static const onTheWay = 'on_the_way'; // driver is driving to the customer
  static const delivered = 'delivered'; // done

  static const all = [pending, accepted, pickedUp, onTheWay, delivered];

  // Human-readable label for the UI.
  static String label(String status) {
    switch (status) {
      case pending:
        return 'Waiting for a driver';
      case accepted:
        return 'Accepted';
      case pickedUp:
        return 'Picked up';
      case onTheWay:
        return 'On the way';
      case delivered:
        return 'Delivered';
      default:
        return status;
    }
  }

  // The status that comes after [status], or null if it's the last one.
  static String? next(String status) {
    final i = all.indexOf(status);
    if (i == -1 || i == all.length - 1) return null;
    return all[i + 1];
  }
}

// One line in an order (e.g. "2 x Pizza").
class OrderItem {
  final String name;
  final double price;
  final int quantity;

  OrderItem({required this.name, required this.price, required this.quantity});

  Map<String, dynamic> toMap() =>
      {'name': name, 'price': price, 'quantity': quantity};

  factory OrderItem.fromMap(Map<String, dynamic> map) => OrderItem(
        name: map['name'] ?? '',
        price: (map['price'] ?? 0).toDouble(),
        quantity: (map['quantity'] ?? 0).toInt(),
      );
}

// An order as stored in the Firestore "orders" collection.
// Similar to a Java POJO: fields + a way to build it from a database document.
class DeliveryOrder {
  final String id;
  final String customerId;
  final String customerName;
  final String restaurantName; // where the driver picks the food up
  final String address;
  final List<OrderItem> items;
  final double total;
  final String status;
  final DateTime? createdAt;

  // Where to deliver (from the customer's phone GPS, may be missing).
  final double? customerLat;
  final double? customerLng;

  // Filled in when a driver accepts the order.
  final String? driverId;
  final String? driverName;
  final double? driverLat;
  final double? driverLng;

  DeliveryOrder({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.restaurantName,
    required this.address,
    required this.items,
    required this.total,
    required this.status,
    this.createdAt,
    this.customerLat,
    this.customerLng,
    this.driverId,
    this.driverName,
    this.driverLat,
    this.driverLng,
  });

  bool get hasDriverLocation => driverLat != null && driverLng != null;
  bool get hasCustomerLocation => customerLat != null && customerLng != null;

  // Build an order from a Firestore document.
  factory DeliveryOrder.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final rawItems = (data['items'] as List?) ?? [];
    return DeliveryOrder(
      id: doc.id,
      customerId: data['customerId'] ?? '',
      customerName: data['customerName'] ?? '',
      // older test orders were created before restaurants existed
      restaurantName: data['restaurantName'] ?? '',
      address: data['address'] ?? '',
      items: rawItems
          .map((e) => OrderItem.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      total: (data['total'] ?? 0).toDouble(),
      status: data['status'] ?? OrderStatus.pending,
      // createdAt is briefly null right after creation (server timestamp)
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      customerLat: (data['customerLat'] as num?)?.toDouble(),
      customerLng: (data['customerLng'] as num?)?.toDouble(),
      driverId: data['driverId'],
      driverName: data['driverName'],
      driverLat: (data['driverLat'] as num?)?.toDouble(),
      driverLng: (data['driverLng'] as num?)?.toDouble(),
    );
  }

  // Short text like "2 x Pizza, 1 x Fries".
  String get itemsSummary =>
      items.map((i) => '${i.quantity} x ${i.name}').join(', ');
}
