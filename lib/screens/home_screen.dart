import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/restaurant_logo.dart';
import 'food_menu_screen.dart';
import 'order_planner_screen.dart';
import 'order_plans_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTab = 0;

  static const List<Widget> _tabs = [
    FoodMenuScreen(),
    OrderPlannerScreen(),
    OrderPlansScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: RestaurantLogo(),
        ),
        title: const Text(AppBrand.appName),
      ),
      body: _tabs[_currentTab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTab,
        onDestinationSelected: (index) => setState(() => _currentTab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_shopping_cart),
            label: 'Plan',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_note),
            label: 'Plans',
          ),
        ],
      ),
    );
  }
}
