import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:go_router/go_router.dart';
import 'package:parallax_orders/core/state/view_state.dart';
import 'package:parallax_orders/core/theme/app_colors.dart';
import 'package:parallax_orders/core/theme/app_theme.dart';
import 'package:parallax_orders/core/widgets/app_top_bar.dart';
import 'package:parallax_orders/core/widgets/view_state_builder.dart';
import 'package:parallax_orders/features/orders/data/orders_excel_exporter.dart';
import 'package:parallax_orders/features/orders/data/orders_export_archive.dart';
import 'package:parallax_orders/features/orders/domain/order_summary.dart';
import 'package:parallax_orders/features/orders/presentation/bloc/orders_list_cubit.dart';
import 'package:parallax_orders/features/orders/presentation/order_details_dialog.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/powered_by_footer.dart';

class OrdersListPage extends StatelessWidget {
  const OrdersListPage({super.key, this.status});

  final String? status;

  Future<void> _download(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final state = context.read<OrdersListCubit>().state;

    if (state is! ViewLoaded<List<OrderSummary>> || state.data.isEmpty) {
      messenger.showSnackBar(
          const SnackBar(content: Text('No orders to download.')));
      return;
    }

    try {
      final file = const OrdersExcelExporter()
          .export(state.data, title: _titleFor(status));

      // Opens the system "Save as" dialog; returns null if the user cancels.
      final saved = await FlutterFileDialog.saveFile(
        params: SaveFileDialogParams(data: file.bytes, fileName: file.name),
      );

      if (saved != null) {
        messenger.showSnackBar(SnackBar(content: Text('Saved ${file.name}')));
        const OrdersExportArchive()
            .save(file, title: _titleFor(status), rows: state.data.length)
            .catchError((_) {});
      }
    } catch (_) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Could not save the Excel file.')));
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  onPressed: () => _download(context),
                ),
              ],
            ),
          ),
          Expanded(
            child: ViewStateBuilder<OrdersListCubit, List<OrderSummary>>(
              onRetry: () => context.read<OrdersListCubit>().load(),
              builder: (context, orders) => RefreshIndicator(
                // Pull down to reload the orders list
                onRefresh: () => context.read<OrdersListCubit>().load(),
                child: orders.isEmpty
                    // ListView (not Center) so pull-to-refresh also works
                    // when the list is empty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 120),
                          Center(
                            child: Text('No orders found',
                                style: TextStyle(color: AppColors.textMuted)),
                          ),
                        ],
                      )
                    : ListView.separated(
                        // Keeps pull-to-refresh working even when content is short
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        itemCount: orders.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => OrderTile(order: orders[i]),
                      ),
              ),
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
        onTap: () => showOrderDetailsDialog(context, order.id),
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
                  onSelected: (value) {
                    if (value == 'track') {
                      context.push('/orders/${order.id}/track');
                    } else if (value == 'remarks') {
                      showOrderDetailsDialog(context, order.id, initialTab: 2);
                    }
                  },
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
