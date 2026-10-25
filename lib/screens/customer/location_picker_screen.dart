import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../services/auth_service.dart';
import '../../services/geocoding_service.dart';
import '../../services/location_service.dart';
import '../../widgets/order_map.dart';

// Full-screen map to choose the delivery location.
// The pin stays in the middle of the screen: the customer moves the map
// under it, then taps "Confirm". No typing needed.
// The location is saved in the customer's profile, so they only do this
// once (or when they tap "Change").
class LocationPickerScreen extends StatefulWidget {
  final AppUser customer;
  const LocationPickerScreen({super.key, required this.customer});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final _controller = MapController();
  late LatLng _center; // the point under the pin
  bool _saving = false;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    // Start at the saved location if there is one.
    final c = widget.customer;
    _center = c.hasDeliveryLocation
        ? LatLng(c.deliveryLat!, c.deliveryLng!)
        : kDefaultMapCenter;
  }

  // Move the map to the phone's GPS position.
  Future<void> _goToMyLocation() async {
    setState(() => _locating = true);
    final messenger = ScaffoldMessenger.of(context);
    final error = await LocationService.ensurePermission();
    final pos = error == null ? await LocationService.currentPosition() : null;
    if (!mounted) return;
    setState(() => _locating = false);
    if (pos == null) {
      messenger.showSnackBar(SnackBar(
          content: Text(error ?? 'Could not get your position. '
              'Move the map to your address instead.')));
      return;
    }
    _controller.move(LatLng(pos.latitude, pos.longitude), 17);
  }

  Future<void> _confirm() async {
    setState(() => _saving = true);
    try {
      // Turn the pin into a readable address, then save it.
      final address =
          await GeocodingService.addressFor(_center.latitude, _center.longitude);
      await AuthService.saveDeliveryLocation(
          widget.customer, _center.latitude, _center.longitude, address);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not save: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Delivery location')),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _controller,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: widget.customer.hasDeliveryLocation ? 17 : 13,
              // Remember the point under the pin every time the map moves.
              onPositionChanged: (camera, _) => _center = camera.center,
              // First time? Jump straight to where the phone is.
              onMapReady: () {
                if (!widget.customer.hasDeliveryLocation) _goToMyLocation();
              },
            ),
            children: [
              osmTileLayer(),
              const SimpleAttributionWidget(
                  source: Text('OpenStreetMap contributors')),
            ],
          ),
          // The pin, drawn on top of the map in the exact centre.
          // Its tip (bottom of the icon) is on the centre point, so we
          // lift it by half its height.
          const IgnorePointer(
            child: Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 48),
                child: Icon(Icons.location_pin, size: 48, color: Colors.red),
              ),
            ),
          ),
          // Help text at the top.
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Move the map to put the pin on your delivery address.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
          ),
          // "My location" button.
          Positioned(
            right: 16,
            bottom: 96,
            child: FloatingActionButton(
              heroTag: 'my-location',
              tooltip: 'My location',
              onPressed: _locating ? null : _goToMyLocation,
              child: _locating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.my_location),
            ),
          ),
          // Confirm button.
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: SafeArea(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16)),
                onPressed: _saving ? null : _confirm,
                icon: _saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.check),
                label: const Text('Confirm this location'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
