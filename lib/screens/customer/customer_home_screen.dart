import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/cart.dart';
import '../profile_screen.dart';
import 'cart_tab.dart';
import 'orders_tab.dart';
import 'restaurants_tab.dart';

// Customer home: a bottom navigation bar with 3 tabs.
class CustomerHomeScreen extends StatefulWidget {
  final AppUser customer;
  const CustomerHomeScreen({super.key, required this.customer});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  int _tab = 0;

  static const _titles = ['Restaurants', 'My Cart', 'My Orders'];

  @override
  Widget build(BuildContext context) {
    final tabs = [
      // "View cart" inside a restaurant jumps to the Cart tab.
      RestaurantsTab(onOpenCart: () => setState(() => _tab = 1)),
      // After ordering, jump to the "My Orders" tab.
      CartTab(
          customer: widget.customer,
          onOrderPlaced: () => setState(() => _tab = 2)),
      OrdersTab(customer: widget.customer),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_tab]),
        actions: [
          IconButton(
            tooltip: 'My profile',
            icon: const Icon(Icons.account_circle),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => ProfileScreen(user: widget.customer)),
            ),
          ),
        ],
      ),
      body: tabs[_tab],
      bottomNavigationBar: ListenableBuilder(
        // Rebuild when the cart changes so the badge count is up to date.
        listenable: Cart.instance,
        builder: (context, _) => NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: [
            const NavigationDestination(
                icon: Icon(Icons.restaurant), label: 'Restaurants'),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: !Cart.instance.isEmpty,
                label: Text('${Cart.instance.count}'),
                child: const Icon(Icons.shopping_cart),
              ),
              label: 'Cart',
            ),
            const NavigationDestination(
                icon: Icon(Icons.receipt_long), label: 'Orders'),
          ],
        ),
      ),
    );
  }
}
