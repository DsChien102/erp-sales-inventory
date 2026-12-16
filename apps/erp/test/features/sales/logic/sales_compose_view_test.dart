import 'dart:ui';

import 'package:erp/features/sales/logic/sales_compose_view.dart';
import 'package:erp/features/sales/logic/sales_draft_list_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('web layout threshold', () {
    expect(composeUsesWebLayout(const Size(1280, 800)), isTrue);
    expect(composeUsesWebLayout(const Size(1024, 800)), isTrue);
    expect(composeUsesWebLayout(const Size(1023, 800)), isFalse);
    expect(composeUsesWebLayout(const Size(1280, 479)), isFalse);
  });

  test('web layout columns', () {
    final l1280 = salesComposeWebLayout(1280);
    expect(l1280.sideWidth, 380);
    expect(l1280.showAmount, isTrue);
    expect(l1280.productWidth, 264);

    final l1180 = salesComposeWebLayout(1180);
    expect(l1180.sideWidth, 320);
    expect(l1180.showAmount, isTrue);
    expect(l1180.productWidth, 224);

    final l1100 = salesComposeWebLayout(1100);
    expect(l1100.sideWidth, 320);
    expect(l1100.showAmount, isFalse);
    expect(l1100.productWidth, 280);

    final l1024 = salesComposeWebLayout(1024);
    expect(l1024.sideWidth, 320);
    expect(l1024.showAmount, isFalse);
    expect(l1024.productWidth, 204);
  });

  test('draft count', () {
    const counts = SalesDraftCounts(mine: 4, all: 6, filtered: 4);
    expect(
      composeDraftCount(
        const SalesDraftListLoaded(
          items: [],
          isDefaultEmpty: false,
          totalCount: 6,
          counts: counts,
        ),
      ),
      4,
    );
    expect(
      composeDraftCount(
        const SalesDraftListLoaded(
          items: [],
          isDefaultEmpty: false,
          totalCount: 6,
        ),
      ),
      6,
    );
    expect(composeDraftCount(const SalesDraftListInitial()), isNull);
    expect(
      composeDraftCount(const SalesDraftListLoading(items: [])),
      isNull,
    );
    expect(
      composeDraftCount(
        const SalesDraftListLoading(
          items: [],
          isFirstLoad: false,
          totalCount: 6,
          counts: counts,
        ),
      ),
      4,
    );
  });

  test('customer subtitle', () {
    expect(
      composeCustomerSubtitle(isWalkIn: true, phone: '0912345678'),
      'Không bắt buộc thông tin',
    );
    expect(
      composeCustomerSubtitle(isWalkIn: false, phone: ' 0912345678 '),
      '0912345678',
    );
    expect(
      composeCustomerSubtitle(isWalkIn: false, phone: null),
      'Chưa có số điện thoại',
    );
    expect(
      composeCustomerSubtitle(isWalkIn: false, phone: '  '),
      'Chưa có số điện thoại',
    );
  });

  test('strike price', () {
    expect(
      composeShowsStrikePrice(appliedMinor: 16000, listMinor: 18000),
      isTrue,
    );
    expect(
      composeShowsStrikePrice(appliedMinor: 18000, listMinor: 18000),
      isFalse,
    );
    expect(
      composeShowsStrikePrice(appliedMinor: 20000, listMinor: 18000),
      isFalse,
    );
    expect(
      composeShowsStrikePrice(appliedMinor: 16000, listMinor: null),
      isFalse,
    );
  });

  test('qty input', () {
    final s3 = parseComposeQuantityInput('3', current: 2);
    expect(s3, isA<ComposeQtySet>());
    expect((s3 as ComposeQtySet).quantity, 3);

    expect(parseComposeQuantityInput('', current: 2), isA<ComposeQtyKeep>());
    expect(parseComposeQuantityInput('0', current: 2), isA<ComposeQtyKeep>());
    expect(parseComposeQuantityInput('2', current: 2), isA<ComposeQtyKeep>());
    expect(
      parseComposeQuantityInput('abc', current: 2),
      isA<ComposeQtyKeep>(),
    );

    final s7 = parseComposeQuantityInput('007', current: 2);
    expect(s7, isA<ComposeQtySet>());
    expect((s7 as ComposeQtySet).quantity, 7);
  });
}
