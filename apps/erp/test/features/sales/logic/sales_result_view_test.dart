import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/sales_result_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  SalesOrderPaymentSummaryDto payment({
    int cash = 0,
    int bank = 0,
    bool withOriginal = true,
  }) {
    final total = cash + bank;
    return SalesOrderPaymentSummaryDto(
      status: total == 0 ? SalesSettlementStatus.unpaid : SalesSettlementStatus.paid,
      orderTotal: MoneyDto(amountMinor: total == 0 ? 441000 : total, currencyCode: 'VND'),
      paidTotal: MoneyDto(amountMinor: total, currencyCode: 'VND'),
      outstandingTotal: MoneyDto(amountMinor: total == 0 ? 441000 : 0, currencyCode: 'VND'),
      originalOrder: withOriginal
          ? SalesOrderPaymentOriginalBreakdownDto(
              orderTotal: MoneyDto(amountMinor: total == 0 ? 441000 : total, currencyCode: 'VND'),
              paidCash: MoneyDto(amountMinor: cash, currencyCode: 'VND'),
              paidBank: MoneyDto(amountMinor: bank, currencyCode: 'VND'),
              outstanding: MoneyDto(amountMinor: total == 0 ? 441000 : 0, currencyCode: 'VND'),
            )
          : null,
    );
  }

  test('method text matches original order payment breakdown', () {
    expect(resultMethodText(payment(cash: 200000, bank: 241000)), 'Tiền mặt + chuyển khoản');
    expect(resultMethodText(payment(bank: 441000)), 'Chuyển khoản');
    expect(resultMethodText(payment(cash: 441000)), 'Tiền mặt');
    expect(resultMethodText(payment(cash: 0, bank: 0)), 'Chưa thanh toán');
    expect(resultMethodText(payment(cash: 0, bank: 0, withOriginal: false)), 'Chưa thanh toán');
    expect(resultMethodText(payment(cash: 441000, withOriginal: false)), 'Tiền mặt');
  });

  test('meta text omits method when payment is null and shows syncing when date null', () {
    final at = DateTime.utc(2026, 11, 22, 3, 32); // 10:32 ICT
    final noPayment = resultMetaText(committedAt: at, payment: null);
    expect(noPayment, isNot(contains('· Tiền mặt')));
    expect(noPayment, isNot(contains('Chưa thanh toán')));
    expect(noPayment, contains('22/11/2026'));

    final syncing = resultMetaText(committedAt: null, payment: payment(cash: 441000));
    expect(syncing, startsWith('Đang đồng bộ'));
    expect(syncing, endsWith('· Tiền mặt'));

    final syncingNoPayment = resultMetaText(committedAt: null, payment: null);
    expect(syncingNoPayment, 'Đang đồng bộ');
  });
}
