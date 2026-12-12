import '../../../core/utils/formatters.dart';

class HistoryEntry {
  const HistoryEntry(this.title, this.subtitle, this.users, {this.avatarUrl});

  final String title;
  final String subtitle;
  final List<String> users;
  final String? avatarUrl;

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
        json['title'] as String,
        json['subtitle'] as String,
        (json['users'] as List).cast<String>(),
        avatarUrl: json['avatar'] as String?,
      );
}

class RemarkEntry {
  const RemarkEntry(this.remarkedBy, this.remark, this.date, this.readBy);

  final String remarkedBy;
  final String remark;
  final String date;
  final int readBy;

  factory RemarkEntry.fromJson(Map<String, dynamic> json) => RemarkEntry(
        json['remarked_by'] as String,
        json['remark'] as String,
        dateTimeText(json['remark_date'] as String),
        (json['read_by'] as num).toInt(),
      );
}

class OrderDetails {
  const OrderDetails({
    required this.id,
    required this.summaryLines,
    required this.merchantLines,
    required this.customerLines,
    required this.orderHistory,
    required this.invoiceHistory,
    required this.remarks,
  });

  final String id;
  final List<String> summaryLines;
  final List<String> merchantLines;
  final List<String> customerLines;
  final List<HistoryEntry> orderHistory;
  final List<HistoryEntry> invoiceHistory;
  final List<RemarkEntry> remarks;

  OrderDetails withRemark(RemarkEntry remark) => OrderDetails(
        id: id,
        summaryLines: summaryLines,
        merchantLines: merchantLines,
        customerLines: customerLines,
        orderHistory: orderHistory,
        invoiceHistory: invoiceHistory,
        remarks: [remark, ...remarks],
      );

  /// [json] is GET /orders/{id}; remarks come from GET /orders/{id}/remarks.
  factory OrderDetails.fromJson(
      Map<String, dynamic> json, List<RemarkEntry> remarks) {
    final s = json['summary'] as Map<String, dynamic>;
    final m = json['merchant'] as Map<String, dynamic>;
    final c = json['customer'] as Map<String, dynamic>;
    List<HistoryEntry> history(String key) => (json[key] as List)
        .map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>))
        .toList();

    return OrderDetails(
      id: json['id'] as String,
      summaryLines: [
        'COD: Rs.${s['cod']}',
        'Weight: ${s['weight_kg']}kg',
        'Created on: ${dateTimeText(s['created_on'] as String)}',
      ],
      merchantLines: [
        '${m['name']}',
        '${m['code']}',
        'Pickup Address: ${m['pickup_address']}',
        'Origin City: ${m['origin_city']}',
        'Origin Warehouse: ${m['origin_warehouse']}',
      ],
      customerLines: [
        '${c['name']}',
        '${c['city']}',
        '${c['email']}',
        '${c['phone']}',
        'Destination City: ${c['destination_city']}',
        'Destination Warehouse: ${c['destination_warehouse']}',
      ],
      orderHistory: history('order_history'),
      invoiceHistory: history('invoice_history'),
      remarks: remarks,
    );
  }
}
