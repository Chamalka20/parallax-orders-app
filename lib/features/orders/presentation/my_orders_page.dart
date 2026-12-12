import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:parallax_orders/core/theme/app_colors.dart';
import 'package:parallax_orders/core/theme/app_theme.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/powered_by_footer.dart';

class OrderStat {
  const OrderStat({
    required this.label,
    required this.value,
    required this.icon,
    this.status,
    this.horizontal = false,
  });

  final String label;
  final String value;
  final String icon;
  final String? status;
  final bool horizontal;
}

const _stats = [
  OrderStat(
      label: 'All Orders', value: '3.1k', icon: 'orders', horizontal: true),
  OrderStat(
      label: 'Draft',
      value: '3.1k',
      icon: 'delivery',
      status: 'draft',
      horizontal: true),
  OrderStat(
      label: 'Confirmed',
      value: '234.1k',
      icon: 'invoice',
      status: 'confirmed'),
  OrderStat(
      label: 'Cancelled',
      value: '122.3k',
      icon: 'pending',
      status: 'cancelled'),
  OrderStat(
      label: 'Delivered', value: '678.7k', icon: 'paid', status: 'delivered'),
  OrderStat(
      label: 'Partially Delivered',
      value: '101.1k',
      icon: 'approved',
      status: 'partially_delivered'),
  OrderStat(
      label: 'Rescheduled',
      value: '678.7k',
      icon: 'paid',
      status: 'rescheduled'),
  OrderStat(
      label: 'Failed To Deliver',
      value: '101.1k',
      icon: 'approved',
      status: 'failed_to_deliver'),
];

class MyOrdersPage extends StatelessWidget {
  const MyOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('My Orders'),
        actions: [
          IconButton(
              icon: const Icon(Icons.notifications_none), onPressed: () {}),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 19,
            mainAxisSpacing: 15,
            childAspectRatio: 0.85,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final s in _stats)
                OrderStatTile(
                  stat: s,
                  // The /orders route comes with the orders list page.
                  onTap: () => context.push(s.status == null
                      ? '/orders'
                      : '/orders?status=${s.status}'),
                ),
            ],
          ),
          const SizedBox(height: 32),
          const PoweredByFooter(),
        ],
      ),
    );
  }
}

class OrderStatTile extends StatelessWidget {
  const OrderStatTile({super.key, required this.stat, required this.onTap});

  final OrderStat stat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon =
        Image.asset('assets/images/${stat.icon}.png', width: 60, height: 60);
    final value = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(stat.value,
          style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark)),
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [cardboxShadow],
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (stat.horizontal)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    icon,
                    const SizedBox(width: 10),
                    Flexible(child: value),
                  ],
                )
              else ...[
                icon,
                const SizedBox(height: 6),
                value,
              ],
              const SizedBox(height: 6),
              Text(
                stat.label,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 16, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
