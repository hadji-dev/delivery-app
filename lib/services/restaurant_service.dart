import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/restaurants.dart';
import '../models/product.dart';
import '../models/restaurant.dart';

// All reads/writes of the "restaurants" collection.
// Customers read it; the admin adds/deletes restaurants and dishes.
class RestaurantService {
  static final _restaurants =
      FirebaseFirestore.instance.collection('restaurants');

  // All restaurants, live, sorted by name.
  static Stream<List<Restaurant>> all() {
    return _restaurants.snapshots().map((snap) {
      final list = snap.docs.map(Restaurant.fromDoc).toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    });
  }

  // One restaurant, live (null if it was deleted).
  static Stream<Restaurant?> watch(String id) {
    return _restaurants
        .doc(id)
        .snapshots()
        .map((doc) => doc.exists ? Restaurant.fromDoc(doc) : null);
  }

  // ---------- Admin ----------

  static Future<void> addRestaurant({
    required String name,
    required String image,
    required String tagline,
    required double rating,
    required String deliveryTime,
  }) {
    return _restaurants.add({
      'name': name,
      'image': image,
      'tagline': tagline,
      'rating': rating,
      'deliveryTime': deliveryTime,
      'menu': [], // dishes are added afterwards
    });
  }

  static Future<void> deleteRestaurant(String id) {
    return _restaurants.doc(id).delete();
  }

  // Add a dish to a restaurant's menu.
  static Future<void> addDish(
    Restaurant r, {
    required String name,
    required double price,
    required String image,
    required String category,
  }) {
    final dish = Product(
      // A unique id: restaurant id + the current time in milliseconds.
      id: '${r.id}-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      price: price,
      image: image,
      category: category,
    );
    return _restaurants.doc(r.id).update({
      // arrayUnion = "add this element to the list"
      'menu': FieldValue.arrayUnion([dish.toMap()]),
    });
  }

  // Remove a dish: save the menu again without it.
  static Future<void> deleteDish(Restaurant r, Product dish) {
    final newMenu =
        r.menu.where((p) => p.id != dish.id).map((p) => p.toMap()).toList();
    return _restaurants.doc(r.id).update({'menu': newMenu});
  }

  // Copy the sample restaurants (lib/data/restaurants.dart) into
  // Firestore. A "batch" writes them all in one go.
  static Future<void> loadSamples() {
    final batch = FirebaseFirestore.instance.batch();
    for (final r in kSampleRestaurants) {
      batch.set(_restaurants.doc(r.id), r.toMap());
    }
    return batch.commit();
  }

  // Delete ALL restaurants, then load the samples again.
  static Future<void> resetToSamples() async {
    final sampleIds = kSampleRestaurants.map((r) => r.id).toSet();
    final existing = await _restaurants.get();
    final batch = FirebaseFirestore.instance.batch();
    for (final doc in existing.docs) {
      // Samples are overwritten below, so only delete the others
      // (a batch must not write the same document twice).
      if (!sampleIds.contains(doc.id)) batch.delete(doc.reference);
    }
    for (final r in kSampleRestaurants) {
      batch.set(_restaurants.doc(r.id), r.toMap());
    }
    return batch.commit();
  }
}
