import 'dart:typed_data';

import 'package:excel/excel.dart';

import '../domain/order_summary.dart';

/// An Excel file that is ready to be saved: its name and its bytes.
class ExportedFile {
  const ExportedFile(this.name, this.bytes);

  final String name;
  final Uint8List bytes;
}

/// Builds an .xlsx file from a list of orders. It does not save anything;
/// the caller decides where the file goes.
class OrdersExcelExporter {
  const OrdersExcelExporter();

  ExportedFile export(
    List<OrderSummary> orders, {
    required String title, // e.g. "All Orders" or "Confirmed"
  }) {
    final excel = Excel.createExcel();
    const sheetName = 'Orders';
    excel.rename(excel.getDefaultSheet()!, sheetName);
    final sheet = excel[sheetName];

    // Header row with a light blue background.
    final headerStyle = CellStyle(
      bold: true,
      backgroundColorHex: ExcelColor.fromHexString('#ECF7FE'),
    );
    const headers = ['No', 'Order No', 'Status'];
    for (var c = 0; c < headers.length; c++) {
      final cell =
          sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0));
      cell.value = TextCellValue(headers[c]);
      cell.cellStyle = headerStyle;
    }

    // One row per order.
    for (var i = 0; i < orders.length; i++) {
      sheet.appendRow([
        IntCellValue(i + 1),
        TextCellValue(orders[i].id),
        TextCellValue(_pretty(orders[i].status)),
      ]);
    }

    sheet.setColumnWidth(0, 6);
    sheet.setColumnWidth(1, 20);
    sheet.setColumnWidth(2, 22);

    final bytes = excel.encode();
    if (bytes == null) throw StateError('Could not create the Excel file.');

    final slug = title.toLowerCase().replaceAll(' ', '_');
    return ExportedFile(
      'orders_${slug}_${_stamp()}.xlsx',
      Uint8List.fromList(bytes),
    );
  }

  /// "partially_delivered" -> "Partially Delivered".
  String _pretty(String status) => status
      .split('_')
      .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
      .join(' ');

  /// 20261212_1530, so each download gets a new file name.
  String _stamp() {
    final d = DateTime.now();
    String p(int n) => n.toString().padLeft(2, '0');
    return '${d.year}${p(d.month)}${p(d.day)}_${p(d.hour)}${p(d.minute)}';
  }
}
