import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:parallax_orders/core/theme/app_colors.dart';
import 'package:parallax_orders/core/theme/app_theme.dart';
import 'package:parallax_orders/core/utils/formatters.dart';
import 'package:parallax_orders/core/widgets/app_top_bar.dart';
import 'package:parallax_orders/core/widgets/view_state_builder.dart';
import 'package:parallax_orders/features/orders/domain/order_summary.dart';
import 'package:parallax_orders/features/orders/presentation/bloc/orders_summary_cubit.dart';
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

const _meta = {
  'all': ('All Orders', 'orders', true),
  'draft': ('Draft', 'delivery', true),
  'confirmed': ('Confirmed', 'invoice', false),
  'cancelled': ('Cancelled', 'pending', false),
  'delivered': ('Delivered', 'paid', false),
  'partially_delivered': ('Partially Delivered', 'approved', false),
  'rescheduled': ('Rescheduled', 'paid', false),
  'failed_to_deliver': ('Failed To Deliver', 'approved', false),
};

OrderStat _toUi(OrderCount c) {
  final (label, icon, horizontal) =
      _meta[c.status] ?? (c.status, 'orders', false);
  return OrderStat(
    label: label,
    icon: icon,
    horizontal: horizontal,
    value: compact(c.count),
    status: c.status == 'all' ? null : c.status,
  );
}

class MyOrdersPage extends StatelessWidget {
  const MyOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: const AppTopBar(title: 'My Orders'),
      body: ViewStateBuilder<OrdersSummaryCubit, List<OrderCount>>(
        onRetry: () => context.read<OrdersSummaryCubit>().load(),
        builder: (context, data) {
          final stats = data.map(_toUi).toList();
          return RefreshIndicator(
            // Pull down to reload the orders summary
            onRefresh: () => context.read<OrdersSummaryCubit>().load(),
            child: ListView(
              // Keeps pull-to-refresh working even when content is short
              physics: const AlwaysScrollableScrollPhysics(),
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
                    for (final s in stats)
                      OrderStatTile(
                        stat: s,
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
        },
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
