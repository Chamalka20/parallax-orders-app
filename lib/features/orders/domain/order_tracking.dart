import 'package:latlong2/latlong.dart';
import '../../../core/utils/formatters.dart';

class TrackPlace {
  const TrackPlace(this.name, this.point);

  final String name;
  final LatLng point;

  factory TrackPlace.fromJson(Map<String, dynamic> json) => TrackPlace(
        json['name'] as String,
        LatLng(
            (json['lat'] as num).toDouble(), (json['lng'] as num).toDouble()),
      );
}

class TrackEvent {
  const TrackEvent(this.title, this.time);

  final String title;
  final String time;

  factory TrackEvent.fromJson(Map<String, dynamic> json) => TrackEvent(
        json['title'] as String,
        dateTimeText(json['time'] as String),
      );
}

class TrackingInfo {
  const TrackingInfo({
    required this.orderId,
    required this.status,
    required this.origin,
    required this.destination,
    required this.riderName,
    required this.riderPhone,
    required this.route,
    required this.currentIndex,
    required this.events,
  });

  final String orderId;
  final String status; // confirmed, delivered, cancelled, ...
  final TrackPlace origin;
  final TrackPlace destination;
  final String riderName;
  final String riderPhone;
  final List<LatLng> route;
  final int currentIndex;
  final List<TrackEvent> events;

  factory TrackingInfo.fromJson(Map<String, dynamic> json) {
    final rider = json['rider'] as Map<String, dynamic>;
    return TrackingInfo(
      orderId: json['order_id'] as String,
      status: json['status'] as String,
      origin: TrackPlace.fromJson(json['origin'] as Map<String, dynamic>),
      destination:
          TrackPlace.fromJson(json['destination'] as Map<String, dynamic>),
      riderName: rider['name'] as String,
      riderPhone: rider['phone'] as String,
      route: (json['route'] as List).map((p) {
        final pair = p as List;
        return LatLng((pair[0] as num).toDouble(), (pair[1] as num).toDouble());
      }).toList(),
      currentIndex: (json['current_index'] as num).toInt(),
      events: (json['events'] as List)
          .map((e) => TrackEvent.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
