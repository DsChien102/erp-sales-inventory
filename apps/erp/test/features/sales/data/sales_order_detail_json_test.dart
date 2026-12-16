import 'package:erp/features/sales/data/mappers/sales_order_inquiry_json.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _baseDetailJson({Object? returnStatus, bool includeReturnStatus = false}) {
  return <String, dynamic>{
    'order': <String, dynamic>{
      'salesOrderId': 'order-1',
      'orderNumber': 'SO-1',
      'version': 3,
      'lifecycleStatus': 'completed',
      'lockStatus': 'unlocked',
      'total': <String, dynamic>{'amountMinor': 100000, 'currencyCode': 'VND'},
    },
    'committedAt': '2026-11-26T07:02:00.000Z',
    'store': <String, dynamic>{
      'storeId': 'store-1',
      'storeCode': 'CH-01',
      'displayName': 'Chi nhánh 1',
    },
    'seller': <String, dynamic>{
      'actorId': 'actor-1',
      'displayName': 'Minh',
    },
    'customer': null,
    'lines': <Map<String, dynamic>>[],
    if (includeReturnStatus) 'returnStatus': returnStatus,
  };
}

void main() {
  test('reads returnStatus when present', () {
    final partial = SalesOrderInquiryJson.detailFromJson(
      _baseDetailJson(includeReturnStatus: true, returnStatus: 'partiallyReturned'),
    );
    expect(partial.returnStatus, SalesOrderReturnProjectionStatus.partiallyReturned);

    final full = SalesOrderInquiryJson.detailFromJson(
      _baseDetailJson(includeReturnStatus: true, returnStatus: 'fullyReturned'),
    );
    expect(full.returnStatus, SalesOrderReturnProjectionStatus.fullyReturned);

    final none = SalesOrderInquiryJson.detailFromJson(
      _baseDetailJson(includeReturnStatus: true, returnStatus: 'none'),
    );
    expect(none.returnStatus, SalesOrderReturnProjectionStatus.none);

    final unknown = SalesOrderInquiryJson.detailFromJson(
      _baseDetailJson(includeReturnStatus: true, returnStatus: 'unexpected_value'),
    );
    expect(unknown.returnStatus, isNull);
  });

  test('missing returnStatus is null', () {
    final dto = SalesOrderInquiryJson.detailFromJson(_baseDetailJson());
    expect(dto.returnStatus, isNull);
  });
}
