import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_create_state.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_create_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f6_samples.dart';

void main() {
  group('stocktake_create_view', () {
    test('local_conflict_matches_server_rule', () {
      final allOpen = t7f6SampleFormOptions(
        openSessions: const [kT7F6OpenAllSession],
      );
      expect(
        localStocktakeConflict(allOpen, StocktakeScopeKind.all)?.sessionId,
        kT7F6Session1Id,
      );
      expect(
        localStocktakeConflict(
          allOpen,
          StocktakeScopeKind.product,
          productId: kT7F6ProdNobivac,
        )?.sessionId,
        kT7F6Session1Id,
      );
      expect(
        localStocktakeConflict(allOpen, StocktakeScopeKind.product),
        isNull,
      );

      final prodOpen = t7f6SampleFormOptions(
        openSessions: const [
          StocktakeOpenSession(
            sessionId: kT7F6Session2Id,
            code: 'KK-261128-02',
            scopeLabel: 'Tylosin 20%',
            status: StocktakeStatus.recount,
            scopeKind: StocktakeScopeKind.product,
            productIds: [kT7F6ProdTylosin],
          ),
        ],
      );
      expect(
        localStocktakeConflict(prodOpen, StocktakeScopeKind.all)?.sessionId,
        kT7F6Session2Id,
      );
      expect(
        localStocktakeConflict(
          prodOpen,
          StocktakeScopeKind.product,
          productId: kT7F6ProdTylosin,
        )?.sessionId,
        kT7F6Session2Id,
      );
      expect(
        localStocktakeConflict(
          prodOpen,
          StocktakeScopeKind.lot,
          productId: kT7F6ProdTylosin,
        )?.sessionId,
        kT7F6Session2Id,
      );
      expect(
        localStocktakeConflict(
          prodOpen,
          StocktakeScopeKind.product,
          productId: kT7F6ProdNobivac,
        ),
        isNull,
      );
    });

    test('web_scope_help', () {
      final opts = t7f6SampleFormOptions();
      expect(
        webScopeHelp(StocktakeScopeKind.all, opts),
        '10 mặt hàng · 8 sản phẩm',
      );
      expect(
        webScopeHelp(StocktakeScopeKind.product, opts),
        'Chọn một sản phẩm',
      );
      expect(
        webScopeHelp(StocktakeScopeKind.lot, opts),
        'Chọn lô cụ thể, vd. lô hết hạn',
      );
    });

    test('picked_target', () {
      final opts = t7f6SampleFormOptions();
      final prodState = StocktakeCreateState(
        status: StocktakeCreateStatus.ready,
        options: opts,
        scopeKind: StocktakeScopeKind.product,
        selectedProductId: kT7F6ProdNobivac,
      );
      expect(webPickedTarget(prodState), (
        title: 'Nobivac DHPPi',
        detail: 'SP-000184 · Lô DH2507, DH2509 · 2 mặt hàng',
        expiredIcon: false,
      ));

      final noLotState = StocktakeCreateState(
        status: StocktakeCreateStatus.ready,
        options: opts,
        scopeKind: StocktakeScopeKind.product,
        selectedProductId: kT7F6ProdAmox,
      );
      expect(webPickedTarget(noLotState), (
        title: 'Amox 500',
        detail: 'SP-000066 · Không theo lô · 1 mặt hàng',
        expiredIcon: false,
      ));

      const noCodeState = StocktakeCreateState(
        status: StocktakeCreateStatus.ready,
        options: StocktakeFormOptions(
          allCount: 1,
          products: [
            StocktakeProductOption(
              id: 'p',
              name: 'Bát ăn',
              code: '',
              uom: 'cái',
              lineCount: 1,
            ),
          ],
          lots: [],
          members: [],
          me: '',
        ),
        scopeKind: StocktakeScopeKind.product,
        selectedProductId: 'p',
      );
      expect(webPickedTarget(noCodeState)?.detail, 'Không theo lô · 1 mặt hàng');

      final expiredFromDetail = StocktakeCreateState(
        status: StocktakeCreateStatus.ready,
        options: opts,
        scopeKind: StocktakeScopeKind.lot,
        selectedProductId: kT7F6ProdTylosin,
        selectedLotId: kT7F6LotTY2408,
        fromStockDetail: true,
      );
      expect(webPickedTarget(expiredFromDetail), (
        title: 'Tylosin 20% · Lô TY2408',
        detail: 'Hết hạn 31/10/2026 · mở từ Chi tiết tồn · 1 mặt hàng',
        expiredIcon: true,
      ));

      final manualLot = StocktakeCreateState(
        status: StocktakeCreateStatus.ready,
        options: opts,
        scopeKind: StocktakeScopeKind.lot,
        selectedProductId: kT7F6ProdNobivac,
        selectedLotId: kT7F6LotDH2509,
      );
      expect(webPickedTarget(manualLot), (
        title: 'Nobivac DHPPi · Lô DH2509',
        detail: 'HSD 20/09/2027 · 1 mặt hàng',
        expiredIcon: false,
      ));
    });

    test('preview_items_order', () {
      final opts = t7f6SampleFormOptions();
      final allState = StocktakeCreateState(
        status: StocktakeCreateStatus.ready,
        options: opts,
        scopeKind: StocktakeScopeKind.all,
      );
      final items = scopePreviewItems(allState);
      expect(items, hasLength(10));
      expect(items.first, (name: 'Amox 500', lot: 'Không theo lô'));
      expect(items[3], (name: 'Nobivac DHPPi', lot: 'Lô DH2507'));
      expect(items[4], (name: 'Nobivac DHPPi', lot: 'Lô DH2509'));
    });

    test('blockers', () {
      final opts = t7f6SampleFormOptions();
      final lotUnpicked = StocktakeCreateState(
        status: StocktakeCreateStatus.ready,
        options: opts,
        scopeKind: StocktakeScopeKind.lot,
      );
      expect(webCreateBlocker(lotUnpicked), 'Chọn phạm vi cụ thể');
      expect(mobileCreateBlocker(lotUnpicked), 'Chọn lô cần kiểm');

      final reasonEmpty = StocktakeCreateState(
        status: StocktakeCreateStatus.ready,
        options: opts,
        scopeKind: StocktakeScopeKind.all,
        reason: '   ',
      );
      expect(webCreateBlocker(reasonEmpty), 'Nhập lý do kiểm kê');
      expect(mobileCreateBlocker(reasonEmpty), 'Nhập lý do kiểm kê');

      final conflict = StocktakeCreateState(
        status: StocktakeCreateStatus.ready,
        options: t7f6SampleFormOptions(
          openSessions: const [kT7F6OpenAllSession],
        ),
        scopeKind: StocktakeScopeKind.all,
      );
      expect(webCreateBlocker(conflict), 'Chọn phạm vi khác');
      expect(mobileCreateBlocker(conflict), isNull);
    });

    test('mobile_open_label', () {
      final opts = t7f6SampleFormOptions();
      final allState = StocktakeCreateState(
        status: StocktakeCreateStatus.ready,
        options: opts,
        scopeKind: StocktakeScopeKind.all,
      );
      expect(mobileOpenLabel(allState), 'Mở phiên · 10 mặt hàng');

      final lotUnpicked = StocktakeCreateState(
        status: StocktakeCreateStatus.ready,
        options: opts,
        scopeKind: StocktakeScopeKind.lot,
      );
      expect(mobileOpenLabel(lotUnpicked), 'Mở phiên kiểm kê');
    });
  });
}
