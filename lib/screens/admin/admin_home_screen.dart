import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../profile_screen.dart';
import 'admin_drivers_tab.dart';
import 'admin_restaurants_tab.dart';

// Admin home: two tabs
//   "Restaurants" -> add/delete restaurants and their dishes
//   "Drivers"     -> add/remove drivers
class AdminHomeScreen extends StatelessWidget {
  final AppUser admin;
  const AdminHomeScreen({super.key, required this.admin});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin'),
          actions: [
            IconButton(
              tooltip: 'My profile',
              icon: const Icon(Icons.account_circle),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProfileScreen(user: admin)),
              ),
            ),
          ],
          bottom: const TabBar(tabs: [
            Tab(icon: Icon(Icons.restaurant), text: 'Restaurants'),
            Tab(icon: Icon(Icons.delivery_dining), text: 'Drivers'),
          ]),
        ),
        body: const TabBarView(children: [
          AdminRestaurantsTab(),
          AdminDriversTab(),
        ]),
      ),
    );
  }
}
