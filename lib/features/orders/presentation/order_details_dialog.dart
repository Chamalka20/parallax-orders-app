import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:parallax_orders/core/di/injection.dart';
import 'package:parallax_orders/core/errors/app_exception.dart';
import 'package:parallax_orders/core/state/view_state.dart';
import 'package:parallax_orders/core/theme/app_colors.dart';
import 'package:parallax_orders/core/widgets/user_avatar.dart';
import 'package:parallax_orders/features/orders/domain/order_details.dart';
import 'package:parallax_orders/features/orders/presentation/bloc/order_details_cubit.dart';
import 'package:timeline_tile/timeline_tile.dart';

// ---------------------------------------------------------------- models

// ---------------------------------------------------------------- dialog
// 0 = Order History, 1 = Invoice History, 2 = General Remark
Future<void> showOrderDetailsDialog(BuildContext context, String orderId,
        {int initialTab = 0}) =>
    showDialog(
      context: context,
      builder: (_) => BlocProvider(
        create: (_) => sl<OrderDetailsCubit>(param1: orderId)..load(),
        child: _OrderDetailsLoader(initialTab: initialTab),
      ),
    );

class _OrderDetailsLoader extends StatelessWidget {
  const _OrderDetailsLoader({required this.initialTab});
  final int initialTab;
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<OrderDetailsCubit, ViewState<OrderDetails>>(
        builder: (context, state) => switch (state) {
          ViewLoaded<OrderDetails>(:final data) =>
            OrderDetailsDialog(order: data, initialTab: initialTab),
          ViewFailure<OrderDetails>(:final message) => AlertDialog(
              content: Text(message),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
                TextButton(
                  onPressed: () => context.read<OrderDetailsCubit>().load(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ViewLoading<OrderDetails>() => const Dialog(
              child: SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
        },
      );
}

class OrderDetailsDialog extends StatefulWidget {
  const OrderDetailsDialog(
      {super.key, required this.order, this.initialTab = 0});

  final OrderDetails order;
  final int initialTab;

  @override
  State<OrderDetailsDialog> createState() => _OrderDetailsDialogState();
}

class _OrderDetailsDialogState extends State<OrderDetailsDialog> {
  static const _tabs = ['Order History', 'Invoice History', 'General Remark'];

  int _tab = 0;
  final _tabsKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    if (widget.initialTab != 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _tabsKey.currentContext != null) _scrollToTabs();
      });
    }
  }

  void _scrollToTabs() => Scrollable.ensureVisible(
        _tabsKey.currentContext!,
        duration: const Duration(milliseconds: 300),
      );

  @override
  Widget build(BuildContext context) {
    final o = widget.order;

    return Dialog(
      backgroundColor: AppColors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.large)),
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(
                      child: Text('View Order Details',
                          style: TextStyle(
                              fontSize: 15, color: AppColors.textMuted)),
                    ),
                    const SizedBox(height: 16),
                    _tile(
                      first: true,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Image.asset('assets/images/ic_invoice.png',
                              width: 56, height: 56),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(o.id,
                                    style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600)),
                              ),
                              const SizedBox(height: 6),
                              ..._lines(o.summaryLines),
                            ],
                          ),
                        ],
                      ),
                    ),
                    _tile(child: _section('Merchant Details', o.merchantLines)),
                    _tile(
                        last: true,
                        child: _section('Customer Details', o.customerLines)),
                    const SizedBox(height: 12),
                    // Tab bar
                    Row(
                      key: _tabsKey,
                      children: [
                        for (var i = 0; i < _tabs.length; i++)
                          Expanded(
                            child: InkWell(
                              onTap: () => setState(() => _tab = i),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      width: 2,
                                      color: _tab == i
                                          ? AppColors.link
                                          : Colors.transparent,
                                    ),
                                  ),
                                ),
                                child: Text(_tabs[i],
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: _tab == i
                                            ? AppColors.textDark
                                            : AppColors.textMuted)),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (_tab == 0) _history(o.orderHistory),
                    if (_tab == 1) _history(o.invoiceHistory),
                    if (_tab == 2) _remarks(o.remarks),
                  ],
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.keyboard_double_arrow_down, size: 20),
              onPressed: _scrollToTabs,
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------ helpers

  /// One timeline row: blue dot on the left, content on the right.
  Widget _tile({
    required Widget child,
    bool first = false,
    bool last = false,
  }) =>
      TimelineTile(
        alignment: TimelineAlign.manual,
        lineXY: 0.0,
        isFirst: first,
        isLast: last,
        indicatorStyle: const IndicatorStyle(
          width: 12,
          height: 12,
          color: AppColors.link,
          padding: EdgeInsets.symmetric(vertical: 4),
        ),
        beforeLineStyle: const LineStyle(color: AppColors.link, thickness: 2),
        endChild: Padding(
          padding: const EdgeInsets.only(left: 12, bottom: 20),
          child: child,
        ),
      );

  Widget _section(String title, List<String> lines) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          ..._lines(lines),
        ],
      );

  List<Widget> _lines(List<String> lines) => [
        for (final l in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Text(l,
                style:
                    const TextStyle(fontSize: 12, color: AppColors.textDark)),
          ),
      ];

  /// Used for both Order History and Invoice History.
  Widget _history(List<HistoryEntry> entries) => Column(
        children: [
          for (var i = 0; i < entries.length; i++)
            _tile(
              first: i == 0,
              last: i == entries.length - 1,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entries[i].title,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w500)),
                    Text(entries[i].subtitle,
                        style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        UserAvatar(url: entries[i].avatarUrl),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final u in entries[i].users)
                              Text(u, style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      );

  Widget _remarks(List<RemarkEntry> remarks) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: _openAddRemark,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add remark'),
            ),
          ),
          const SizedBox(height: 20),
          if (remarks.isEmpty)
            const Text('No remarks yet.',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
          for (var i = 0; i < remarks.length; i++)
            _tile(
              first: i == 0,
              last: i == remarks.length - 1,
              child: Column(
                children: [
                  _kv('Remarked By', Text(remarks[i].remarkedBy)),
                  _kv('Remark', Text(remarks[i].remark)),
                  _kv(
                    'Tags',
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.cancelled.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('No Specified Tags',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.cancelled)),
                      ),
                    ),
                  ),
                  _kv('Remark Date', Text(remarks[i].date)),
                  _kv('Read By', Text('${remarks[i].readBy}')),
                ],
              ),
            ),
        ],
      );

  Widget _kv(String key, Widget value) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: DefaultTextStyle(
          style: const TextStyle(fontSize: 12, color: AppColors.textDark),
          child: Row(
            children: [
              SizedBox(width: 80, child: Text(key)),
              const SizedBox(width: 12, child: Text(':')),
              Expanded(child: value),
            ],
          ),
        ),
      );

  Future<void> _openAddRemark() async {
    // Read the cubit now: the new dialog is a separate route and can't see it.
    final cubit = context.read<OrderDetailsCubit>();
    final ctrl = TextEditingController();
    var sending = false;
    String? error;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setLocal) => AlertDialog(
          title: const Text('Add remark', style: TextStyle(fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: ctrl,
                enabled: !sending,
                autofocus: true,
                minLines: 2,
                maxLines: 4,
                maxLength: 200,
                decoration: InputDecoration(
                  hintText: 'Write your remark',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.small),
                  ),
                ),
              ),
              if (error != null)
                Text(error!,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.cancelled)),
            ],
          ),
          actions: [
            TextButton(
              onPressed:
                  sending ? null : () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: sending
                  ? null
                  : () async {
                      final text = ctrl.text.trim();
                      if (text.isEmpty) {
                        setLocal(() => error = 'Please enter a remark.');
                        return;
                      }
                      setLocal(() {
                        sending = true;
                        error = null;
                      });
                      try {
                        await cubit.addRemark(text);
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop();
                        }
                      } catch (e) {
                        setLocal(() {
                          sending = false;
                          error = e is AppException
                              ? e.message
                              : 'Could not add the remark.';
                        });
                      }
                    },
              child: sending
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
  }
}
