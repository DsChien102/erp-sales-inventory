import 'package:erp/features/sales/data/mappers/sales_payment_json.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _m(int v) => {'amountMinor': v, 'currencyCode': 'VND'};

Map<String, dynamic> _baseSummary(List<dynamic> returnSlips) => {
  'status': 'paid',
  'orderTotal': _m(369000),
  'paidTotal': _m(369000),
  'outstandingTotal': _m(0),
  'refundedTotal': _m(95000),
  'netCollectedTotal': _m(369000),
  'originalPayableTotal': _m(441000),
  'adjustmentTotal': _m(-72000),
  'collectedCash': _m(369000),
  'collectedBank': _m(0),
  'returnSlips': returnSlips,
};

void main() {
  test('payment summary netDifference parsed', () {
    final dto = SalesPaymentJson.paymentSummaryFromJson(
      _baseSummary([
        {
          'slipNumber': 'DT-000012',
          'customerPaysExtra': _m(0),
          'netDifference': _m(-95000),
        },
      ]),
    );
    expect(dto.returnSlips.single.netDifference?.amountMinor, -95000);
  });

  test('payment summary netDifference missing', () {
    final dto = SalesPaymentJson.paymentSummaryFromJson(
      _baseSummary([
        {
          'slipNumber': 'DT-000012',
          'customerPaysExtra': _m(0),
        },
      ]),
    );
    expect(dto.returnSlips.single.netDifference, isNull);

    expect(
      () => SalesPaymentJson.paymentSummaryFromJson(
        _baseSummary([
          {
            'slipNumber': 'DT-000012',
            'customerPaysExtra': _m(0),
            'netDifference': 'bad',
          },
        ]),
      ),
      throwsA(isA<FormatException>()),
    );
  });
}
