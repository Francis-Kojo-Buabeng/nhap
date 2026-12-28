import 'package:flutter/material.dart';
import 'package:nhap/core/theme/app_colors.dart';

/// The green circle that links a hospital in the list to its pin on the map.
/// Shows a cross when the hospitals are not in order.
class NumberBadge extends StatelessWidget {
  const NumberBadge(this.number, {this.size = 28, super.key});

  final int? number;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AppColors.primary,
      shape: BoxShape.circle,
      border: Border.all(color: AppColors.card, width: 2),
    ),
    child: switch (number) {
      final number? => Text(
        '$number',
        textScaler: TextScaler.noScaling, // Must stay inside the circle.
        style: TextStyle(
          color: AppColors.card,
          fontSize: size * 0.5,
          height: 1,
          fontWeight: FontWeight.w700,
        ),
      ),
      null => Icon(Icons.add, color: AppColors.card, size: size * 0.7),
    },
  );
}
