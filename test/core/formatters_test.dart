import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_orders/core/utils/formatters.dart';

void main() {
  group('compact', () {
    test('keeps numbers under 1000 as they are', () {
      expect(compact(0), '0');
      expect(compact(76), '76');
      expect(compact(999), '999');
    });

    test('uses k for thousands and drops a trailing .0', () {
      expect(compact(1000), '1k');
      expect(compact(3100), '3.1k');
      expect(compact(234100), '234.1k');
    });

    test('uses M for millions', () {
      expect(compact(1500000), '1.5M');
      expect(compact(2000000), '2M');
    });
  });

  group('dateTimeText', () {
    test('formats an ISO date as dd/MM/yyyy HH:mm', () {
      expect(dateTimeText('2023-06-08T20:28:00'), '08/06/2023 20:28');
    });

    test('pads single digit day, month, hour and minute', () {
      expect(dateTimeText('2026-01-05T07:03:00'), '05/01/2026 07:03');
    });
  });
}
