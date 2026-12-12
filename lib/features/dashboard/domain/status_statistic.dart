class StatusStatistic {
  const StatusStatistic({
    required this.status,
    required this.orders,
    required this.charge,
    required this.ratio,
  });

  final String status; // e.g. pickup_rider_assigned
  final int orders;
  final num charge;
  final num ratio; // percentage

  factory StatusStatistic.fromJson(Map<String, dynamic> json) =>
      StatusStatistic(
        status: json['status'] as String,
        orders: (json['orders'] as num).toInt(),
        charge: json['charge'] as num,
        ratio: json['ratio'] as num,
      );
}
