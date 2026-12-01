import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/restaurant_logo.dart';
import 'food_menu_screen.dart';
import 'order_planner_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTab = 0; // an index to count the active bottom-nav

  static const List<Widget> _tabs = [ // tab pages
    FoodMenuScreen(),
    OrderPlannerScreen(),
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
      body: _tabs[_currentTab], //shows the page for selected tab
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
        ],
      ),
    );
  }
}
