import 'package:flutter/material.dart';

import '../../data/restaurants.dart';
import '../../models/restaurant.dart';
import '../../services/restaurant_service.dart';
import '../../widgets/app_image.dart';
import '../../widgets/dialogs.dart';
import 'admin_menu_screen.dart';

// List of restaurants with "add" and "delete".
// Tap a restaurant to edit its menu.
class AdminRestaurantsTab extends StatelessWidget {
  const AdminRestaurantsTab({super.key});

  Future<void> _add(BuildContext context) async {
    final result = await formDialog(context,
        title: 'New restaurant',
        withImage: true,
        fields: const [
          FormFieldSpec('Name'),
          FormFieldSpec('Short description', initial: 'Pizza · Pasta'),
          FormFieldSpec('Rating (0 to 5)', initial: '4.5', isNumber: true),
          FormFieldSpec('Delivery time', initial: '25-35 min'),
        ]);
    if (result == null) return; // cancelled
    final values = result.values;
    await RestaurantService.addRestaurant(
      name: values[0],
      image: result.image,
      tagline: values[1],
      rating: parseNumber(values[2]).clamp(0, 5).toDouble(),
      deliveryTime: values[3],
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('${values[0]} added. Tap it to add dishes.')));
    }
  }

  Future<void> _delete(BuildContext context, Restaurant r) async {
    final ok = await confirmDialog(context,
        title: 'Delete ${r.name}?',
        message: 'It will disappear from the app for all customers. '
            'Past orders are not affected.');
    if (ok) await RestaurantService.deleteRestaurant(r.id);
  }

  Future<void> _reset(BuildContext context) async {
    final ok = await confirmDialog(context,
        title: 'Reset restaurants?',
        confirmText: 'Reset',
        message: 'ALL current restaurants (and the dishes you added) will be '
            'deleted and replaced by the ${kSampleRestaurants.length} sample '
            'restaurants. Past orders are not affected.');
    if (!ok) return;
    await RestaurantService.resetToSamples();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Restaurants reset to the samples.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-restaurant',
        onPressed: () => _add(context),
        icon: const Icon(Icons.add),
        label: const Text('Restaurant'),
      ),
      body: StreamBuilder<List<Restaurant>>(
        stream: RestaurantService.all(),
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data!;
          if (list.isEmpty) return const _EmptyState();
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 88), // room for the button
            // One extra row at the end for the "Reset" button.
            itemCount: list.length + 1,
            itemBuilder: (context, i) {
              if (i == list.length) {
                return Center(
                  child: TextButton.icon(
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('Reset to the sample restaurants'),
                    onPressed: () => _reset(context),
                  ),
                );
              }
              final r = list[i];
              return Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: ListTile(
                  leading: AppImage(r.image, width: 56, height: 56),
                  title: Text(r.name),
                  subtitle: Text('${r.tagline} · ${r.menu.length} dishes'),
                  trailing: IconButton(
                    tooltip: 'Delete restaurant',
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _delete(context, r),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => AdminMenuScreen(restaurantId: r.id)),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// No restaurants yet: offer to load the 10 sample ones.
class _EmptyState extends StatefulWidget {
  const _EmptyState();

  @override
  State<_EmptyState> createState() => _EmptyStateState();
}

class _EmptyStateState extends State<_EmptyState> {
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('No restaurants yet.', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.download),
              label: Text(
                  'Load the ${kSampleRestaurants.length} sample restaurants'),
              onPressed: _loading
                  ? null
                  : () async {
                      setState(() => _loading = true);
                      await RestaurantService.loadSamples();
                      if (mounted) setState(() => _loading = false);
                    },
            ),
            const SizedBox(height: 8),
            const Text('or add your own with the + button.'),
          ],
        ),
      ),
    );
  }
}
