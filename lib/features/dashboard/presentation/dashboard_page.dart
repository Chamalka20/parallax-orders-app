import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:parallax_orders/core/theme/app_colors.dart';
import 'package:parallax_orders/core/theme/app_theme.dart';
import 'package:parallax_orders/core/utils/formatters.dart';
import 'package:parallax_orders/core/widgets/app_drawer.dart';
import 'package:parallax_orders/core/widgets/powered_by_footer.dart';
import 'package:go_router/go_router.dart';
import 'package:parallax_orders/core/widgets/view_state_builder.dart';
import 'package:parallax_orders/features/dashboard/domain/dashboard_stats.dart';
import 'package:parallax_orders/features/dashboard/presentation/bloc/dashboard_cubit.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Dashboard',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: ViewStateBuilder<DashboardCubit, DashboardStats>(
          onRetry: () => context.read<DashboardCubit>().load(),
          builder: (context, s) => RefreshIndicator(
            // Pull down to reload the dashboard data
            onRefresh: () => context.read<DashboardCubit>().load(),
            child: ListView(
              // Keeps pull-to-refresh working even when content is short
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                StatsSection(
                  title: 'Orders Statistics',
                  items: [
                    StatItem('orders', compact(s.ordersCount), 'Orders\nCount'),
                    StatItem('delivery', compact(s.deliveryCharge),
                        'Total\nDelivery\nCharge'),
                  ],
                ),
                const SizedBox(height: 16),
                StatsSection(
                  title: 'Finance Statistics',
                  items: [
                    StatItem(
                        'invoice', compact(s.invoiceValue), 'Invoice\nvalue'),
                    StatItem('pending', compact(s.pendingInvoice),
                        'Pending\nInvoice'),
                    StatItem('paid', compact(s.paidInvoiceValue),
                        'Paid\nInvoice\nvalue'),
                    StatItem('approved', compact(s.approvedInvoice),
                        'Approved\nInvoice'),
                  ],
                ),
                const SizedBox(height: 16),
                StatusCard(
                    onShowDetails: () => context.push('/status-statistics')),
                const SizedBox(height: 32),
                const PoweredByFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// White card with a soft shadow, shared by all sections.
class DashboardCard extends StatelessWidget {
  const DashboardCard({super.key, required this.radius, required this.child});

  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [cardboxShadow],
      ),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}

class StatsSection extends StatelessWidget {
  const StatsSection({super.key, required this.title, required this.items});

  final String title;
  final List<StatItem> items;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      radius: 8,
      child: Column(
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          const SizedBox(height: 20),
          // Two items per row
          for (var i = 0; i < items.length; i += 2)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: items[i]),
                  Expanded(
                    child:
                        i + 1 < items.length ? items[i + 1] : const SizedBox(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class StatItem extends StatelessWidget {
  const StatItem(this.icon, this.value, this.label, {super.key});

  final String icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset('assets/images/$icon.png', width: 45, height: 45),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.textMuted2,
                    fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class StatusCard extends StatelessWidget {
  const StatusCard({super.key, required this.onShowDetails});

  final VoidCallback onShowDetails;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      radius: 16,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Status Statistics',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: onShowDetails,
                  child: const Text(
                    'show details',
                    style: TextStyle(color: AppColors.link, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Center(
              child: Image.asset(
                'assets/images/purchase-order.png',
                width: 50,
                height: 50,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
