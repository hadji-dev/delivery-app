import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../models/order.dart';
import '../../services/auth_service.dart';
import '../../services/location_service.dart';
import '../../services/order_service.dart';
import '../../widgets/order_map.dart';
import '../../widgets/status_widgets.dart';

// The screen a driver uses during a delivery:
//  - shows the map (driver + customer)
//  - a button to move the order to the next status
//  - shares the driver's GPS position with the customer while this
//    screen is open and the order isn't delivered yet
class DriverOrderScreen extends StatefulWidget {
  final AppUser driver;
  final String orderId;

  const DriverOrderScreen(
      {super.key, required this.driver, required this.orderId});

  @override
  State<DriverOrderScreen> createState() => _DriverOrderScreenState();
}

class _DriverOrderScreenState extends State<DriverOrderScreen> {
  StreamSubscription<Position>? _locationSub;
  String? _locationError;
  bool _updating = false;

  @override
  void initState() {
    super.initState();
    _startSharingLocation();
  }

  @override
  void dispose() {
    // Very important: stop listening to GPS when leaving the screen,
    // otherwise it keeps running (and draining the battery).
    _stopSharingLocation();
    super.dispose();
  }

  Future<void> _startSharingLocation() async {
    // No need to share anything for an order that's already delivered.
    final order = await OrderService.watchOrder(widget.orderId).first;
    if (order.status == OrderStatus.delivered) return;

    final error = await LocationService.ensurePermission();
    if (!mounted) return;
    if (error != null) {
      setState(() => _locationError = error);
      return;
    }
    setState(() => _locationError = null);

    // Send the first position right away, then every time we move.
    final first = await LocationService.currentPosition();
    if (first != null) _sendPosition(first);

    _locationSub = LocationService.positionStream().listen(
      _sendPosition,
      onError: (e) {
        if (mounted) setState(() => _locationError = e.toString());
      },
    );
  }

  void _stopSharingLocation() {
    _locationSub?.cancel();
    _locationSub = null;
  }

  void _sendPosition(Position p) {
    OrderService.updateDriverLocation(widget.orderId, p.latitude, p.longitude);
  }

  Future<void> _advance(DeliveryOrder o) async {
    final next = OrderStatus.next(o.status);
    if (next == null) return;
    setState(() => _updating = true);
    try {
      await OrderService.updateStatus(o.id, next);
      if (next == OrderStatus.delivered) {
        _stopSharingLocation();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Delivery completed ✅')));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
    if (mounted) setState(() => _updating = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Delivery')),
      body: StreamBuilder<DeliveryOrder>(
        stream: OrderService.watchOrder(widget.orderId),
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final o = snap.data!;
          final next = OrderStatus.next(o.status);
          final delivered = o.status == OrderStatus.delivered;

          return Column(
            children: [
              Expanded(
                child: OrderMap(
                  driver: o.hasDriverLocation
                      ? LatLng(o.driverLat!, o.driverLng!)
                      : null,
                  customer: o.hasCustomerLocation
                      ? LatLng(o.customerLat!, o.customerLng!)
                      : null,
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _locationBanner(delivered),
                    const SizedBox(height: 8),
                    Text(o.customerName,
                        style: Theme.of(context).textTheme.titleLarge),
                    if (o.restaurantName.isNotEmpty)
                      Text('🍽️ Pick up at: ${o.restaurantName}'),
                    Text('📍 Deliver to: ${o.address}'),
                    Text('🧾 ${o.itemsSummary}'),
                    Text('💰 ${o.total.toStringAsFixed(2)} TND'),
                    const Divider(height: 24),
                    StatusSteps(o.status),
                    const SizedBox(height: 16),
                    if (next != null)
                      FilledButton.icon(
                        onPressed: _updating ? null : () => _advance(o),
                        icon: const Icon(Icons.arrow_forward),
                        label: Text('Mark as "${OrderStatus.label(next)}"'),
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

  // Shows whether the location is being shared.
  Widget _locationBanner(bool delivered) {
    if (delivered) {
      return const Text('Order delivered. Location sharing stopped.',
          style: TextStyle(color: Colors.green));
    }
    if (_locationError != null) {
      return Row(
        children: [
          const Icon(Icons.location_off, color: Colors.red),
          const SizedBox(width: 8),
          Expanded(
              child: Text(_locationError!,
                  style: const TextStyle(color: Colors.red))),
          TextButton(
              onPressed: _startSharingLocation, child: const Text('Retry')),
        ],
      );
    }
    return const Row(
      children: [
        Icon(Icons.my_location, color: Colors.green),
        SizedBox(width: 8),
        Text('Sharing your location with the customer'),
      ],
    );
  }
}
