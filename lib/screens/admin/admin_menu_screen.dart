import 'package:flutter/material.dart';

import '../../models/product.dart';
import '../../models/restaurant.dart';
import '../../services/restaurant_service.dart';
import '../../widgets/app_image.dart';
import '../../widgets/dialogs.dart';

// Edit one restaurant's menu: add and delete dishes.
class AdminMenuScreen extends StatelessWidget {
  final String restaurantId;
  const AdminMenuScreen({super.key, required this.restaurantId});

  Future<void> _addDish(BuildContext context, Restaurant r) async {
    // Suggest the first existing category to save typing.
    final suggested = r.categories.isNotEmpty ? r.categories.first : '';
    final result = await formDialog(context,
        title: 'New dish',
        withImage: true,
        fields: [
          const FormFieldSpec('Dish name'),
          const FormFieldSpec('Price (TND)', isNumber: true),
          FormFieldSpec('Category (e.g. Pizza, Drinks)', initial: suggested),
        ]);
    if (result == null) return;
    final values = result.values;
    await RestaurantService.addDish(
      r,
      name: values[0],
      price: parseNumber(values[1]),
      image: result.image,
      category: values[2],
    );
  }

  Future<void> _deleteDish(
      BuildContext context, Restaurant r, Product dish) async {
    final ok = await confirmDialog(context,
        title: 'Delete ${dish.name}?',
        message: 'It will be removed from the ${r.name} menu.');
    if (ok) await RestaurantService.deleteDish(r, dish);
  }

  @override
  Widget build(BuildContext context) {
    // Live: the list updates as soon as a dish is added or deleted.
    return StreamBuilder<Restaurant?>(
      stream: RestaurantService.watch(restaurantId),
      builder: (context, snap) {
        final r = snap.data;
        if (r == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: snap.connectionState == ConnectionState.waiting
                  ? const CircularProgressIndicator()
                  : const Text('This restaurant was deleted.'),
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(title: Text('${r.name} — menu')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _addDish(context, r),
            icon: const Icon(Icons.add),
            label: const Text('Dish'),
          ),
          body: r.menu.isEmpty
              ? const Center(
                  child: Text('No dishes yet.\nAdd one with the + button.',
                      textAlign: TextAlign.center))
              : ListView(
                  padding: const EdgeInsets.only(bottom: 88),
                  children: [
                    // Same grouping by category as the customer sees.
                    for (final category in r.categories) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                        child: Text(category,
                            style: Theme.of(context).textTheme.titleMedium),
                      ),
                      for (final dish in r.itemsIn(category))
                        ListTile(
                          leading:
                              AppImage(dish.image, width: 56, height: 56),
                          title: Text(dish.name),
                          subtitle:
                              Text('${dish.price.toStringAsFixed(2)} TND'),
                          trailing: IconButton(
                            tooltip: 'Delete dish',
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.red),
                            onPressed: () => _deleteDish(context, r, dish),
                          ),
                        ),
                    ],
                  ],
                ),
        );
      },
    );
  }
}
