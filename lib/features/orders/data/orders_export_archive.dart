import 'package:cloud_firestore/cloud_firestore.dart';

import 'orders_excel_exporter.dart';

/// Keeps a copy of every exported Excel file in Firestore.
class OrdersExportArchive {
  const OrdersExportArchive();

  Future<void> save(
    ExportedFile file, {
    required String title,
    required int rows,
  }) async {
    // A Firestore document can hold at most 1 MiB, so skip very large files.
    if (file.bytes.length > 900 * 1024) return;

    await FirebaseFirestore.instance.collection('order_exports').add({
      'fileName': file.name,
      'title': title,
      'rows': rows,
      'createdAt': FieldValue.serverTimestamp(),
      'data': Blob(file.bytes), // the .xlsx content
    });
  }
}
