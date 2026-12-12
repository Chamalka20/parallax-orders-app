class DashboardStats {
  const DashboardStats({
    required this.ordersCount,
    required this.deliveryCharge,
    required this.invoiceValue,
    required this.pendingInvoice,
    required this.paidInvoiceValue,
    required this.approvedInvoice,
  });

  final num ordersCount;
  final num deliveryCharge;
  final num invoiceValue;
  final num pendingInvoice;
  final num paidInvoiceValue;
  final num approvedInvoice;

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    final orders = json['orders'] as Map<String, dynamic>;
    final finance = json['finance'] as Map<String, dynamic>;
    return DashboardStats(
      ordersCount: orders['count'] as num,
      deliveryCharge: orders['delivery_charge'] as num,
      invoiceValue: finance['invoice_value'] as num,
      pendingInvoice: finance['pending_invoice'] as num,
      paidInvoiceValue: finance['paid_invoice_value'] as num,
      approvedInvoice: finance['approved_invoice'] as num,
    );
  }
}
