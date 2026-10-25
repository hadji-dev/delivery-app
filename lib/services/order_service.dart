import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/order.dart';
import 'auth_service.dart';
import 'cart.dart';

// All reads/writes of the "orders" collection.
//
// Firestore "snapshots()" return a Stream: every time the data changes in
// the database, the stream emits the new data. Our screens use
// StreamBuilder to redraw automatically -> this is what makes the order
// status and driver position "live".
class OrderService {
  static final _orders = FirebaseFirestore.instance.collection('orders');

  // ---------- Customer ----------

  // Create a new order from one restaurant's cart, delivered to the
  // customer's saved location.
  static Future<void> placeOrder({
    required AppUser customer,
    required RestaurantCart cart,
  }) async {
    final items = cart.items.entries
        .map((e) => OrderItem(
              name: e.key.name,
              price: e.key.price,
              quantity: e.value,
            ).toMap())
        .toList();

    await _orders.add({
      'customerId': customer.uid,
      'customerName': customer.name,
      'restaurantName': cart.restaurant.name,
      'address': customer.deliveryAddress ?? '',
      'items': items,
      'total': cart.total,
      'status': OrderStatus.pending,
      'createdAt': FieldValue.serverTimestamp(),
      'customerLat': customer.deliveryLat,
      'customerLng': customer.deliveryLng,
      // driverId, driverName, driverLat, driverLng are added later,
      // when a driver accepts the order.
    });
  }

  // All orders of one customer, newest first.
  // (We sort in the app instead of in the query so Firestore doesn't
  // ask us to create a "composite index".)
  static Stream<List<DeliveryOrder>> customerOrders(String customerId) {
    return _orders
        .where('customerId', isEqualTo: customerId)
        .snapshots()
        .map(_toSortedList);
  }

  // One order, live.
  static Stream<DeliveryOrder> watchOrder(String orderId) {
    return _orders.doc(orderId).snapshots().map(DeliveryOrder.fromDoc);
  }

  // ---------- Driver ----------

  // Orders that no driver has taken yet.
  static Stream<List<DeliveryOrder>> availableOrders() {
    return _orders
        .where('status', isEqualTo: OrderStatus.pending)
        .snapshots()
        .map(_toSortedList);
  }

  // Orders this driver has accepted.
  static Stream<List<DeliveryOrder>> driverOrders(String driverId) {
    return _orders
        .where('driverId', isEqualTo: driverId)
        .snapshots()
        .map(_toSortedList);
  }

  // Accept an order. We use a transaction so two drivers can't accept
  // the same order at the same moment: we re-check that it's still
  // "pending" right before writing.
  // Returns false if someone else already took it.
  static Future<bool> acceptOrder(String orderId, AppUser driver) {
    final ref = _orders.doc(orderId);
    return FirebaseFirestore.instance.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (snap.data()?['status'] != OrderStatus.pending) return false;
      tx.update(ref, {
        'status': OrderStatus.accepted,
        'driverId': driver.uid,
        'driverName': driver.name,
      });
      return true;
    });
  }

  static Future<void> updateStatus(String orderId, String status) {
    return _orders.doc(orderId).update({'status': status});
  }

  // Called repeatedly while the driver shares their location.
  static Future<void> updateDriverLocation(
      String orderId, double lat, double lng) {
    return _orders.doc(orderId).update({'driverLat': lat, 'driverLng': lng});
  }

  // ---------- Helpers ----------

  static List<DeliveryOrder> _toSortedList(QuerySnapshot snap) {
    final list = snap.docs.map(DeliveryOrder.fromDoc).toList();
    // Newest first. Orders without a time yet (just created) go on top.
    list.sort((a, b) {
      final ta = a.createdAt ?? DateTime.now();
      final tb = b.createdAt ?? DateTime.now();
      return tb.compareTo(ta);
    });
    return list;
  }
}
