import 'package:flutter/material.dart';

import '../../models/restaurant.dart';
import '../../services/restaurant_service.dart';
import '../../widgets/app_image.dart';
import 'restaurant_screen.dart';

// First thing the customer sees: the list of restaurants (from
// Firestore, live: restaurants added or deleted by the admin appear or
// disappear right away). Tapping one opens its menu.
class RestaurantsTab extends StatelessWidget {
  // Called when the customer taps "View cart" inside a restaurant,
  // so the home screen can switch to the Cart tab.
  final VoidCallback onOpenCart;

  const RestaurantsTab({super.key, required this.onOpenCart});

  Future<void> _open(BuildContext context, Restaurant r) async {
    // RestaurantScreen returns true when the user tapped "View cart".
    final goToCart = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => RestaurantScreen(restaurant: r)),
    );
    if (goToCart == true) onOpenCart();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Restaurant>>(
      stream: RestaurantService.all(),
      builder: (context, snap) {
        if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final restaurants = snap.data!;
        if (restaurants.isEmpty) {
          return const Center(child: Text('No restaurants yet.'));
        }
        return _buildList(context, restaurants);
      },
    );
  }

  Widget _buildList(BuildContext context, List<Restaurant> restaurants) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: restaurants.length,
      itemBuilder: (context, i) {
        final r = restaurants[i];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          clipBehavior: Clip.antiAlias, // so the tap ripple has round corners
          child: InkWell(
            onTap: () => _open(context, r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Big photo across the top of the card.
                AppImage(r.image,
                    width: double.infinity, height: 150, radius: 0),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.name,
                                style:
                                    Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 2),
                            Text(r.tagline,
                                style: TextStyle(color: Colors.grey.shade700)),
                          ],
                        ),
                      ),
                      _RatingAndTime(r),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// "⭐ 4.7 · 🕒 25-35 min"
class _RatingAndTime extends StatelessWidget {
  final Restaurant r;
  const _RatingAndTime(this.r);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.star, size: 16, color: Colors.amber),
        const SizedBox(width: 2),
        Text(r.rating.toStringAsFixed(1)),
        const SizedBox(width: 12),
        const Icon(Icons.schedule, size: 16, color: Colors.grey),
        const SizedBox(width: 2),
        Text(r.deliveryTime),
      ],
    );
  }
}
