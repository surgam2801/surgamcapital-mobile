import 'package:flutter_test/flutter_test.dart';
import 'package:surgam_capital/features/portfolio/presentation/server_records.dart';

void main() {
  test('reads a SIP from the server', () {
    final sip = ServerRecord.sip({
      'schemeName': 'Alpha Fund',
      'amount': 5000,
      'sipDay': 5,
      'nextInstalment': '2027-01-05',
      'status': 'ACTIVE',
    });
    expect(sip.title, 'Alpha Fund');
    expect(sip.detail, '₹5,000 a month · day 5 · next 2027-01-05');
    expect(sip.status, 'Active');
  });

  test('reads an order from the server', () {
    final order = ServerRecord.order({
      'reference': 'SC-ORD-1',
      'mode': 'LUMPSUM',
      'status': 'PENDING',
      'amount': 2000,
      'createdAt': '2026-12-13T05:00:00.000Z',
      'lines': [
        {'schemeName': 'Alpha Fund'},
      ],
    });
    expect(order.detail, 'Lump sum · ₹2,000 · 2026-12-13 · SC-ORD-1');
    expect(order.status, 'Pending payment');
  });
}
