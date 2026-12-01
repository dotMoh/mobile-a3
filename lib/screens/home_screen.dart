import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/restaurant_logo.dart';
import 'food_menu_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
      body: const FoodMenuScreen(),
    );
  }
}
