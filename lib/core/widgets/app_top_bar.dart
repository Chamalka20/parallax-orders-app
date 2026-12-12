import 'package:flutter/material.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    this.title,
    this.onNotificationTap,
    this.actions,
  });

  final String? title;
  final VoidCallback? onNotificationTap;

  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: title == null ? null : Text(title!),
      actions: actions ??
          [
            IconButton(
              icon: const Icon(Icons.notifications_none),
              onPressed: onNotificationTap ?? () {},
            ),
          ],
    );
  }
}
