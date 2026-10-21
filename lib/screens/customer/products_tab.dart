import 'package:flutter/material.dart';

import '../../models/product.dart';
import '../../services/cart.dart';

// List of products with an "add to cart" button.
class ProductsTab extends StatelessWidget {
  const ProductsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(8),
      itemCount: kProducts.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final p = kProducts[i];
        return ListTile(
          leading: Text(p.emoji, style: const TextStyle(fontSize: 36)),
          title: Text(p.name),
          subtitle: Text('${p.price.toStringAsFixed(2)} TND'),
          trailing: IconButton.filledTonal(
            icon: const Icon(Icons.add_shopping_cart),
            onPressed: () {
              Cart.instance.add(p);
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(
                  content: Text('${p.name} added to cart'),
                  duration: const Duration(seconds: 1),
                ));
            },
          ),
        );
      },
    );
  }
}
