import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:parallax_orders/core/theme/app_colors.dart';
import 'package:parallax_orders/core/theme/app_theme.dart';
import 'package:parallax_orders/core/widgets/app_top_bar.dart';
import 'package:parallax_orders/features/orders/presentation/order_details_dialog.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/powered_by_footer.dart';

class OrderSummary {
  const OrderSummary(this.id, this.status);
  final String id;
  final String status;
}

const _orders = [
  OrderSummary('CFC0060300', 'confirmed'),
  OrderSummary('CFC0060301', 'cancelled'),
  OrderSummary('CFC0060302', 'delivered'),
  OrderSummary('CFC0060303', 'confirmed'),
  OrderSummary('CFC0060304', 'cancelled'),
  OrderSummary('CFC0060305', 'delivered'),
  OrderSummary('CFC0060306', 'confirmed'),
];

class OrdersListPage extends StatelessWidget {
  const OrdersListPage({super.key, this.status});

  final String? status;

  @override
  Widget build(BuildContext context) {
    final orders = status == null
        ? _orders
        : _orders.where((o) => o.status == status).toList();

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: const AppTopBar(title: 'My Orders'),
      body: Column(
        children: [
          // Sub header: back arrow, title, download button.
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Row(
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                  onPressed: () => context.canPop()
                      ? context.pop()
                      : context.go('/my-orders'),
                ),
                Expanded(
                  child: Text(
                    _titleFor(status),
                    style: const TextStyle(
                        fontSize: 16, color: AppColors.textDark),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.file_download_outlined,
                      color: AppColors.textMuted),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          Expanded(
            child: orders.isEmpty
                ? const Center(
                    child: Text('No orders found',
                        style: TextStyle(color: AppColors.textMuted)))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    itemCount: orders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => OrderTile(order: orders[i]),
                  ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: PoweredByFooter(),
          ),
        ],
      ),
    );
  }

  static String _titleFor(String? status) {
    if (status == null) return 'All Orders';
    return status
        .split('_')
        .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }
}

class OrderTile extends StatelessWidget {
  const OrderTile({super.key, required this.order});

  final OrderSummary order;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [cardboxShadow],
      ),
      child: InkWell(
        onTap: () =>
            showOrderDetailsDialog(context, OrderDetails.demo(order.id)),
        child: Padding(
          padding: const EdgeInsets.only(left: 12, right: 4, top: 3, bottom: 3),
          child: SizedBox(
            height: 44,
            child: Row(
              children: [
                Expanded(
                  child: Text(order.id,
                      style: const TextStyle(
                          fontSize: 14, color: AppColors.textMuted3)),
                ),
                StatusChip(status: order.status),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert,
                      size: 18, color: AppColors.textDark),
                  padding: EdgeInsets.zero,
                  onSelected: (value) {},
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'remarks', child: Text('Remarks')),
                    PopupMenuItem(value: 'track', child: Text('Track order')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final String status;

  static const _colors = {
    'confirmed': AppColors.chipConfirmed,
    'cancelled': AppColors.chipCancelled,
    'delivered': AppColors.chipDelivered,
    'partially_delivered': AppColors.partiallyDelivered,
    'rescheduled': AppColors.pickedUp,
    'failed_to_deliver': AppColors.cancelled,
  };

  @override
  Widget build(BuildContext context) {
    final color = _colors[status] ?? AppColors.textMuted;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        OrdersListPage._titleFor(status),
        style: TextStyle(fontSize: 14, color: color),
      ),
    );
  }
}
