import 'package:flutter/material.dart';
import 'package:parallax_orders/core/theme/app_colors.dart';

class PoweredByFooter extends StatelessWidget {
  const PoweredByFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Powered by curfox.lk',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 11,
        color: AppColors.textLight,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
