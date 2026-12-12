import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:parallax_orders/core/theme/app_colors.dart';
import 'package:parallax_orders/core/theme/app_theme.dart';
import 'package:parallax_orders/features/orders/domain/order_tracking.dart';
import 'package:parallax_orders/features/orders/presentation/bloc/tracking_cubit.dart';
import 'package:timeline_tile/timeline_tile.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/view_state_builder.dart';

/// Shows where an order is on its way from the origin warehouse to the
/// customer: a map with the route, the parcel's position and a timeline.
class OrderTrackingPage extends StatelessWidget {
  const OrderTrackingPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: const AppTopBar(title: 'My Orders'),
      body: Column(
        children: [
          // Sub header: back arrow and title.
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
            child: Row(
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                  onPressed: () => context.canPop()
                      ? context.pop()
                      : context.go('/my-orders'),
                ),
                const Text('Track Order',
                    style: TextStyle(fontSize: 16, color: AppColors.textDark)),
              ],
            ),
          ),
          Expanded(
            child: ViewStateBuilder<TrackingCubit, TrackingInfo>(
              onRetry: () => context.read<TrackingCubit>().load(),
              builder: (context, info) => _TrackingView(info: info),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackingView extends StatefulWidget {
  const _TrackingView({required this.info});

  final TrackingInfo info;

  @override
  State<_TrackingView> createState() => _TrackingViewState();
}

class _TrackingViewState extends State<_TrackingView> {
  late int _pos = widget.info.currentIndex; // parcel position on the route
  Timer? _timer;

  List<LatLng> get _route => widget.info.route;
  bool get _arrived => _pos >= _route.length - 1;

  @override
  void initState() {
    super.initState();
    // The mock API has no live GPS, so for the demo the parcel moves along
    // the route every 2 seconds until it reaches the customer.
    final finished = {'delivered', 'cancelled'}.contains(widget.info.status);
    if (!finished) {
      _timer = Timer.periodic(const Duration(seconds: 2), (t) {
        if (_arrived) {
          t.cancel();
        } else {
          setState(() => _pos++);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _statusText {
    switch (widget.info.status) {
      case 'delivered':
        return 'Delivered';
      case 'cancelled':
        return 'Cancelled';
      default:
        return _arrived ? 'Arrived at destination' : 'On the way';
    }
  }

  Color get _statusColor {
    switch (widget.info.status) {
      case 'delivered':
        return AppColors.chipDelivered;
      case 'cancelled':
        return AppColors.chipCancelled;
      default:
        return AppColors.chipConfirmed;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(flex: 5, child: _buildMap()),
        Expanded(flex: 4, child: _buildDetails()),
      ],
    );
  }

  // ------------------------------------------------------------------ map

  Widget _buildMap() {
    final info = widget.info;

    return FlutterMap(
      options: MapOptions(
        initialCameraFit: CameraFit.bounds(
          bounds: LatLngBounds.fromPoints(_route),
          padding: const EdgeInsets.all(48),
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.parallax_orders',
        ),
        PolylineLayer(
          polylines: [
            // Part of the route still to travel.
            Polyline(
              points: _route.sublist(_pos),
              strokeWidth: 5,
              color: AppColors.link,
            ),
            // Part already travelled.
            Polyline(
              points: _route.sublist(0, _pos + 1),
              strokeWidth: 5,
              color: AppColors.primaryDark,
            ),
          ],
        ),
        MarkerLayer(
          markers: [
            _marker(info.origin.point, Icons.warehouse, AppColors.primaryDark),
            _marker(
                info.destination.point, Icons.home, AppColors.chipCancelled),
            _marker(_route[_pos], Icons.local_shipping, AppColors.primaryLight,
                size: 44),
          ],
        ),
        // ignore: deprecated_member_use
        const RichAttributionWidget(
          // ignore: deprecated_member_use
          attributions: [TextSourceAttribution('OpenStreetMap contributors')],
        ),
      ],
    );
  }

  Marker _marker(LatLng point, IconData icon, Color color,
          {double size = 36}) =>
      Marker(
        point: point,
        width: size,
        height: size,
        child: Container(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [cardboxShadow],
          ),
          child: Icon(icon, color: Colors.white, size: size * 0.55),
        ),
      );

  // -------------------------------------------------------------- details

  Widget _buildDetails() {
    final info = widget.info;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [cardboxShadow],
      ),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(info.orderId,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: _statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(_statusText,
                    style: TextStyle(fontSize: 13, color: _statusColor)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _infoRow(Icons.warehouse, 'From', info.origin.name),
          _infoRow(Icons.home, 'To', info.destination.name),
          _infoRow(Icons.two_wheeler, 'Rider',
              '${info.riderName}  ·  ${info.riderPhone}'),
          const SizedBox(height: 12),
          const Text('Delivery progress',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          for (var i = 0; i < info.events.length; i++)
            TimelineTile(
              alignment: TimelineAlign.manual,
              lineXY: 0.0,
              isFirst: i == 0,
              isLast: i == info.events.length - 1,
              indicatorStyle: const IndicatorStyle(
                width: 12,
                height: 12,
                color: AppColors.link,
                padding: EdgeInsets.symmetric(vertical: 4),
              ),
              beforeLineStyle:
                  const LineStyle(color: AppColors.link, thickness: 2),
              endChild: Padding(
                padding: const EdgeInsets.only(left: 12, bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(info.events[i].title,
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w500)),
                    Text(info.events[i].time,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textMuted)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: AppColors.textMuted),
            const SizedBox(width: 8),
            SizedBox(
              width: 48,
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textMuted)),
            ),
            Expanded(
              child: Text(value, style: const TextStyle(fontSize: 13)),
            ),
          ],
        ),
      );
}
