import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/order.dart';

// Where no position is known at all (Tunis city centre).
const kDefaultMapCenter = LatLng(36.8065, 10.1815);

// The map pictures ("tiles") come from OpenStreetMap.
// Shared by every map in the app.
TileLayer osmTileLayer() => TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      // OpenStreetMap asks every app to identify itself.
      userAgentPackageName: 'com.internship.delivery_app',
    );

// A map (OpenStreetMap tiles via flutter_map) showing the driver and/or
// the delivery address. When the driver position changes, the map
// follows the driver.
class OrderMap extends StatefulWidget {
  final LatLng? driver;
  final LatLng? customer;

  const OrderMap({super.key, this.driver, this.customer});

  // The map for one order: the driver (once they share their position)
  // and the delivery address.
  factory OrderMap.forOrder(DeliveryOrder o) => OrderMap(
        driver:
            o.hasDriverLocation ? LatLng(o.driverLat!, o.driverLng!) : null,
        customer: o.hasCustomerLocation
            ? LatLng(o.customerLat!, o.customerLng!)
            : null,
      );

  @override
  State<OrderMap> createState() => _OrderMapState();
}

class _OrderMapState extends State<OrderMap> {
  final _controller = MapController();

  LatLng get _center =>
      widget.driver ?? widget.customer ?? kDefaultMapCenter;

  @override
  void didUpdateWidget(covariant OrderMap old) {
    super.didUpdateWidget(old);
    // Driver moved -> move the camera to the new position.
    if (widget.driver != null && widget.driver != old.driver) {
      _controller.move(widget.driver!, _controller.camera.zoom);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: _controller,
      options: MapOptions(initialCenter: _center, initialZoom: 15),
      children: [
        osmTileLayer(),
        MarkerLayer(
          markers: [
            if (widget.customer != null)
              Marker(
                point: widget.customer!,
                width: 40,
                height: 40,
                child: const Icon(Icons.home, color: Colors.blue, size: 36),
              ),
            if (widget.driver != null)
              Marker(
                point: widget.driver!,
                width: 44,
                height: 44,
                child: const Icon(Icons.delivery_dining,
                    color: Colors.red, size: 40),
              ),
          ],
        ),
        // Required credit for OpenStreetMap data.
        const SimpleAttributionWidget(
          source: Text('OpenStreetMap contributors'),
        ),
      ],
    );
  }
}
