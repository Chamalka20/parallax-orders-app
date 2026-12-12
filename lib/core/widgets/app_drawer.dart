import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:parallax_orders/core/theme/app_colors.dart';

/// Side menu shared by all main pages.
/// Usage: Scaffold(drawer: const AppDrawer(), ...)
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  static const _items = [
    _DrawerItem('Dashboard', Icons.dashboard_outlined, '/dashboard'),
    _DrawerItem('My Orders', Icons.inventory_2_outlined, '/my-orders'),
    _DrawerItem(
        'Status Statistics', Icons.bar_chart_outlined, '/status-statistics'),
  ];

  void _open(BuildContext context, String path) {
    Navigator.of(context).pop();
    context.go(path);
  }

  void _logout(BuildContext context) {
    Navigator.of(context).pop();

    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final current = GoRouterState.of(context).uri.path;

    return Drawer(
      backgroundColor: AppColors.white,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
                20, MediaQuery.of(context).padding.top + 24, 20, 24),
            decoration:
                const BoxDecoration(gradient: AppColors.primaryGradient),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.white,
                  child: Icon(Icons.storefront, color: AppColors.primaryDark),
                ),
                SizedBox(height: 12),
                Text(
                  'Merchant',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (final item in _items)
            _DrawerTile(
              item: item,
              selected: current == item.path,
              onTap: () => _open(context, item.path),
            ),
          const Spacer(),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.cancelled),
            title: const Text('Logout',
                style: TextStyle(color: AppColors.cancelled)),
            onTap: () => _logout(context),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _DrawerItem {
  const _DrawerItem(this.title, this.icon, this.path);
  final String title;
  final IconData icon;
  final String path;
}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _DrawerItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primaryDark : AppColors.textMuted;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: ListTile(
        selected: selected,
        selectedTileColor: AppColors.tileBackground,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.small)),
        leading: Icon(item.icon, color: color),
        title: Text(
          item.title,
          style: TextStyle(
            color: color,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
