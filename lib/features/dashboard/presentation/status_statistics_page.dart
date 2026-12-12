import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:parallax_orders/core/theme/app_colors.dart';
import 'package:parallax_orders/core/theme/app_theme.dart';
import 'package:parallax_orders/core/widgets/app_drawer.dart';
import '../../../../core/widgets/powered_by_footer.dart';

class StatusStat {
  const StatusStat({
    required this.title,
    required this.icon,
    required this.orders,
    required this.charge,
    required this.ratio,
  });

  final String title;

  final String icon;
  final String orders;
  final String charge;
  final String ratio;
}

const _stats = [
  StatusStat(
      title: 'Pickup Rider Assigned',
      icon: 'ic_pickup_rider',
      orders: '76',
      charge: '50371.50',
      ratio: '67%'),
  StatusStat(
      title: 'Picked Up',
      icon: 'ic_pick_up',
      orders: '0',
      charge: '0.00',
      ratio: '0%'),
  StatusStat(
      title: 'Confirmed',
      icon: 'ic_confirmed',
      orders: '0',
      charge: '0.00',
      ratio: '0%'),
  StatusStat(
      title: 'Cancelled',
      icon: 'ic_status_pie',
      orders: '0',
      charge: '0.00',
      ratio: '0%'),
  StatusStat(
      title: 'Delivered',
      icon: 'ic_delivered',
      orders: '0',
      charge: '0.00',
      ratio: '0%'),
  StatusStat(
      title: 'Partially Delivered',
      icon: 'ic_partially',
      orders: '0',
      charge: '0.00',
      ratio: '0%'),
];

class StatusStatisticsPage extends StatefulWidget {
  const StatusStatisticsPage({super.key});

  @override
  State<StatusStatisticsPage> createState() => _StatusStatisticsPageState();
}

class _StatusStatisticsPageState extends State<StatusStatisticsPage> {
  int? _expanded = 0; // first card open, like the design

  void _toggle(int i) => setState(() => _expanded = _expanded == i ? null : i);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        actions: [
          IconButton(
              icon: const Icon(Icons.notifications_none), onPressed: () {}),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                onPressed: () => context.pop(),
              ),
              const Text('Status Statistics',
                  style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < _stats.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: StatusCard(
                stat: _stats[i],
                expanded: _expanded == i,
                onTap: () => _toggle(i),
              ),
            ),
          Center(
            child: TextButton(
              onPressed: () {},
              child: const Column(
                children: [
                  Text('see more', style: TextStyle(color: AppColors.link)),
                  Icon(Icons.keyboard_arrow_down,
                      size: 18, color: AppColors.link),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const PoweredByFooter(),
        ],
      ),
    );
  }
}

class StatusCard extends StatelessWidget {
  const StatusCard({
    super.key,
    required this.stat,
    required this.expanded,
    required this.onTap,
  });

  final StatusStat stat;
  final bool expanded;
  final VoidCallback onTap;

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
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: Column(
              children: [
                Row(
                  children: [
                    Center(
                      child: Image.asset(
                        'assets/images/${stat.icon}.png',
                        width: 40,
                        height: 40,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(stat.title,
                          style: const TextStyle(
                              fontSize: 14, color: AppColors.textMuted)),
                    ),
                    if (!expanded)
                      const Icon(Icons.keyboard_arrow_down,
                          color: AppColors.textMuted),
                  ],
                ),
                if (expanded) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricTile(
                          label: 'Delivery Charge',
                          icon: 'delivery_charge',
                          value: stat.charge,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MetricTile(
                          label: 'No of Orders',
                          icon: 'orders_count',
                          value: stat.orders,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const SizedBox(width: 24),
                      Expanded(
                        child: Text('Ratio  :  ${stat.ratio}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textMuted,
                                fontWeight: FontWeight.w500)),
                      ),
                      const Icon(Icons.keyboard_arrow_up,
                          size: 24, color: AppColors.textMuted),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.icon,
    required this.value,
  });

  final String label;
  final String icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.large),
          color: AppColors.tileBackground),
      child: Column(
        children: [
          Text(label,
              style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/images/$icon.png', width: 50, height: 50),
              const SizedBox(width: 8),
              Flexible(
                child: Text(value,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
