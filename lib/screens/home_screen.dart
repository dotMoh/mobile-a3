import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/restaurant_logo.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: RestaurantLogo(),
        ),
        title: const Text(AppBrand.appName),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const RestaurantLogo(size: 120),
            const SizedBox(height: 24),
            Text(
              AppBrand.appName,
              style: textTheme.headlineMedium?.copyWith(
                color: AppBrand.coffeeBrown,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(AppBrand.tagline, style: textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
