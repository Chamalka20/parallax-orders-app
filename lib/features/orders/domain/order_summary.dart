/// One tile of the My Orders grid.
class OrderCount {
  const OrderCount(this.status, this.count);

  final String status;
  final num count;

  factory OrderCount.fromJson(Map<String, dynamic> json) =>
      OrderCount(json['status'] as String, json['count'] as num);
}

/// One row of the orders list.
class OrderSummary {
  const OrderSummary(this.id, this.status);

  final String id;
  final String status;

  factory OrderSummary.fromJson(Map<String, dynamic> json) =>
      OrderSummary(json['id'] as String, json['status'] as String);
}
