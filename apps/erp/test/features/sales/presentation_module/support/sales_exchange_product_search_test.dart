import 'dart:async';

import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/presentation/models/shared/sales_sellable_product_vm.dart';
import 'package:erp/features/sales/presentation/support/sales_exchange_product_search.dart';
import 'package:flutter_test/flutter_test.dart';

SalesProductSelection _sel(String id, String name) => SalesProductSelection(
  productId: 'p-$id',
  productUnitId: id,
  productName: name,
  sku: 'SKU-$id',
  unitLabel: 'Tuýp',
  unitPrice: const MoneyDto(amountMinor: 148000, currencyCode: 'VND'),
  stockQuantity: 3,
);

void main() {
  test('debounce runs latest query only', () async {
    final queries = <String>[];
    final search = SalesExchangeProductSearch(
      searchProducts: (query) async {
        queries.add(query);
        return [_sel('u1', 'Result for $query')];
      },
      debounceDuration: const Duration(milliseconds: 20),
    );
    addTearDown(search.dispose);

    search.search('f');
    search.search('fr');
    search.search('front');

    expect(queries, isEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(queries, ['front']);
    expect(search.status, ExchangeProductSearchStatus.ready);
    expect(search.items, hasLength(1));
  });

  test('stale result ignored', () async {
    final first = Completer<List<SalesProductSelection>>();
    final second = Completer<List<SalesProductSelection>>();
    var call = 0;

    final search = SalesExchangeProductSearch(
      searchProducts: (query) {
        call++;
        return call == 1 ? first.future : second.future;
      },
      debounceDuration: Duration.zero,
    );
    addTearDown(search.dispose);

    final f1 = search.runNow('old');
    final f2 = search.runNow('new');

    second.complete([_sel('new-1', 'New')]);
    await f2;
    expect(search.items.single.productUnitId, 'new-1');

    first.complete([_sel('old-1', 'Old')]);
    await f1;
    expect(search.items.single.productUnitId, 'new-1');
  });

  test('empty and error statuses do not keep raw error string', () async {
    var shouldFail = false;
    final search = SalesExchangeProductSearch(
      searchProducts: (query) async {
        if (shouldFail) throw Exception('RAW_SECRET_DB_STACK');
        return const [];
      },
      debounceDuration: Duration.zero,
    );
    addTearDown(search.dispose);

    await search.runNow('nothing');
    expect(search.status, ExchangeProductSearchStatus.empty);
    expect(search.items, isEmpty);

    shouldFail = true;
    await search.runNow('boom');
    expect(search.status, ExchangeProductSearchStatus.error);
    expect(search.items, isEmpty);
  });
}
