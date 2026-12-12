import 'package:flutter/material.dart';

/// Design tokens taken from the Figma file.
class AppColors {
  static const Color primaryDark = Color(0xFF033D8C);
  static const Color primaryLight = Color(0xFF0598D1);
  static const Color background = Color(0xFFF9FCFE);
  static const Color white = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF1B1F3B);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color textMuted2 = Color(0xFF6C6868);
  static const Color textMuted3 = Color(0xFF606060);
  static const Color textLight = Color(0xFF979797);
  static const Color link = Color(0xFF6ACCF5);
  static const Color buttonShadow = Color(0x937E72F2);
  static const Color tileBackground = Color(0xFFECF7FE);

  static const Color chipConfirmed = Color(0xFF1E73BE);
  static const Color chipCancelled = Color(0xFF822E22);
  static const Color chipDelivered = Color(0xFF19813C);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primaryDark, primaryLight],
  );

  // Status colours (approximated from the Status Statistics screen).
  static const Color pickupRiderAssigned = Color(0xFF7C6CF2);
  static const Color pickedUp = Color(0xFFFF9F43);
  static const Color confirmed = Color(0xFF22C55E);
  static const Color cancelled = Color(0xFFEF4444);
  static const Color delivered = Color(0xFF5EEAD4);
  static const Color partiallyDelivered = Color(0xFF0EA5E9);
}

class AppRadius {
  static const double small = 8;
  static const double large = 16;
}
