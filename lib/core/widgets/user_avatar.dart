import 'package:flutter/material.dart';
import 'package:parallax_orders/core/theme/app_colors.dart';

/// Round profile photo from a URL; shows a person icon if there is no URL
/// or the image can't be loaded.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, this.url, this.radius = 12});

  final String? url;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      color: AppColors.tileBackground,
      alignment: Alignment.center,
      child:
          Icon(Icons.person, size: radius * 1.2, color: AppColors.primaryLight),
    );

    return SizedBox(
      width: radius * 2,
      height: radius * 2,
      child: ClipOval(
        child: url == null
            ? fallback
            : Image.network(
                url!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => fallback,
                loadingBuilder: (_, child, progress) =>
                    progress == null ? child : fallback,
              ),
      ),
    );
  }
}
