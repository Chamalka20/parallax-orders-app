import 'package:flutter/material.dart';
import 'package:parallax_orders/core/theme/app_colors.dart';
import 'package:timeline_tile/timeline_tile.dart';

import '../../../core/theme/app_theme.dart';

// ---------------------------------------------------------------- models

class HistoryEntry {
  const HistoryEntry(this.title, this.subtitle, this.users);
  final String title;
  final String subtitle;
  final List<String> users;
}

class RemarkEntry {
  const RemarkEntry(this.remarkedBy, this.remark, this.date, this.readBy);
  final String remarkedBy;
  final String remark;
  final String date;
  final int readBy;
}

class OrderDetails {
  const OrderDetails({
    required this.id,
    required this.summary,
    required this.merchant,
    required this.customer,
    required this.orderHistory,
    required this.invoiceHistory,
    required this.remarks,
  });

  final String id;
  final List<String> summary; // COD, weight, created on
  final List<String> merchant;
  final List<String> customer;
  final List<HistoryEntry> orderHistory;
  final List<HistoryEntry> invoiceHistory;
  final List<RemarkEntry> remarks;

  // TODO: replace with the response of GET /orders/{id}.
  factory OrderDetails.demo(String id) => OrderDetails(
        id: id,
        summary: const [
          'COD: Rs.250',
          'Weight: 1kg',
          'Created on: 02/06/2023 14:49',
        ],
        merchant: const [
          'Iphone Store',
          'MC-0002',
          'Pickup Address: 280, Duplication Road, Colombo',
          'Origin City: Nugegoda',
          'Origin Warehouse: Trans Express',
        ],
        customer: const [
          'Mr. john Deo',
          'Nugegoda',
          'john@gmail.com',
          '0777678340',
          'Destination City: Colombo 01',
          'Destination Warehouse: Trans Express',
        ],
        orderHistory: const [
          HistoryEntry(
              'DELIVERED',
              'Collected COD Rs. 250.00. Rider: Test 09 Rider',
              ['Demo Admin', 'Super Admin']),
          HistoryEntry(
              'ASSIGNED TO DESTINATION RIDER',
              'Collected COD Rs. 250.00. Rider: Test 09 Rider',
              ['Demo Admin', 'Super Admin']),
          HistoryEntry(
              'RECEIVED TO ORIGIN WAREHOUSE',
              'Collected COD Rs. 250.00. Rider: Test 09 Rider',
              ['Demo Admin', 'Super Admin']),
        ],
        invoiceHistory: const [
          HistoryEntry('Approved', 'LKR 804', ['Demo Admin', 'Super Admin']),
          HistoryEntry('Deposited', 'LKR 804', ['Demo Admin', 'Super Admin']),
          HistoryEntry('Pending', 'LKR 804', ['Demo Admin', 'Super Admin']),
        ],
        remarks: const [
          RemarkEntry('Mr. John Deo', 'Stock sold out', '08/06/2023 20:28', 1),
          RemarkEntry('Mr. Emma Deo', 'Stock sold out', '04/06/2023 20:28', 2),
        ],
      );
}

// ---------------------------------------------------------------- dialog

Future<void> showOrderDetailsDialog(BuildContext context, OrderDetails order) =>
    showDialog(
      context: context,
      builder: (_) => OrderDetailsDialog(order: order),
    );

class OrderDetailsDialog extends StatefulWidget {
  const OrderDetailsDialog({super.key, required this.order});

  final OrderDetails order;

  @override
  State<OrderDetailsDialog> createState() => _OrderDetailsDialogState();
}

class _OrderDetailsDialogState extends State<OrderDetailsDialog> {
  static const _tabs = ['Order History', 'Invoice History', 'General Remark'];

  int _tab = 0;
  final _tabsKey = GlobalKey();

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
                              ..._lines(o.summary),
                            ],
                          ),
                        ],
                      ),
                    ),
                    _tile(child: _section('Merchant Details', o.merchant)),
                    _tile(
                        last: true,
                        child: _section('Customer Details', o.customer)),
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
                        const CircleAvatar(
                          radius: 12,
                          backgroundColor: AppColors.tileBackground,
                          child: Icon(Icons.person,
                              size: 14, color: AppColors.primaryLight),
                        ),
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
        children: [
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
}
