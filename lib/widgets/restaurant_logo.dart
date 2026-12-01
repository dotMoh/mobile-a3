import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class RestaurantLogo extends StatelessWidget {
  final double size;

  const RestaurantLogo({super.key, this.size = 36});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.coffee,
        color: AppBrand.primaryRed,
        size: size * 0.6,
      ),
    );
  }
}
