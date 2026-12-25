import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/costing/costing_repository.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/presentation/costing/cost_versions_sheet.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f1_samples.dart';

class _FakeCostingRepo extends Fake implements CostingRepository {
  CostVersionList? result;
  Object? error;
  Completer<CostVersionList>? completer;

  @override
  Future<CostVersionList> versions(String productId) async {
    if (completer != null) return completer!.future;
    if (error != null) throw error!;
    return result ?? t7f2CostVersionsRc();
  }
}

Future<void> _openSheet(
  WidgetTester tester, {
  required _FakeCostingRepo repo,
  String productId = 'rc',
  String name = 'Royal Canin Mini Adult 2kg',
  String uom = 'gói',
  CostMethod method = CostMethod.moving,
  ValueChanged<String?>? onResult,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await getIt.reset();
  getIt.registerSingleton<CostingRepository>(repo);
  addTearDown(() async => getIt.reset());

  await tester.pumpWidget(
    MaterialApp(
      theme: VTheme.lightTheme,
      home: Builder(
        builder: (context) => Scaffold(
          body: ElevatedButton(
            onPressed: () async {
              final r = await showCostVersionsSheet(
                context,
                productId: productId,
                name: name,
                uom: uom,
                method: method,
              );
              onResult?.call(r);
            },
            child: const Text('Mở lịch sử'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Mở lịch sử'));
  if (repo.completer != null) {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  } else {
    await tester.pumpAndSettle();
  }
}

void main() {
  group('CostVersionsSheet (390x844)', () {
    testWidgets('versions_sheet_list', (tester) async {
      await _openSheet(tester, repo: _FakeCostingRepo());

      expect(find.text('Lịch sử giá vốn'), findsOneWidget);
      expect(
        find.text('Royal Canin Mini Adult 2kg · giá chính thức theo gói'),
        findsOneWidget,
      );
      expect(find.text('342.000 đ/gói'), findsOneWidget);
      expect(find.text('Đang dùng'), findsOneWidget);
      expect(find.text('Chốt kỳ 10/2026 · 03/11/2026'), findsOneWidget);
      expect(find.text('+3.500 đ'), findsNWidgets(2));
      expect(find.text('+1,0%'), findsNWidgets(2));
      expect(find.text('Lần đầu công bố'), findsOneWidget);
      expect(
        find.text(
          'Phương pháp Bình quân liên hoàn. Bấm một lần để xem lần tính đã công bố.',
        ),
        findsOneWidget,
      );
      expect(find.text('Đóng'), findsNothing);
    });

    testWidgets('versions_sheet_row_returns_run_id', (tester) async {
      String? picked;
      await _openSheet(
        tester,
        repo: _FakeCostingRepo(),
        onResult: (r) => picked = r,
      );
      await tester.tap(find.text('338.500 đ/gói'));
      await tester.pumpAndSettle();
      expect(picked, 'run-2610-g');
    });

    // Chưa công bố lần nào thì giá tạm luôn là liên hoàn, kể cả khi chọn cuối kỳ.
    for (final method in CostMethod.values) {
      testWidgets('versions_sheet_empty_${method.name}', (tester) async {
        await _openSheet(
          tester,
          repo: _FakeCostingRepo()..result = t7f2CostVersionsEmptyNob(),
          productId: 'nob',
          name: 'Nobivac DHPPi',
          uom: 'hộp',
          method: method,
        );
        expect(find.text('Chưa có giá vốn chính thức'), findsOneWidget);
        expect(
          find.text(
            'Sản phẩm đang dùng giá tạm theo bình quân liên hoàn cho tới lần công bố đầu tiên.',
          ),
          findsOneWidget,
        );
      });
    }

    testWidgets('versions_sheet_loading', (tester) async {
      await _openSheet(
        tester,
        repo: _FakeCostingRepo()..completer = Completer<CostVersionList>(),
      );
      expect(find.byType(InventoryLoading), findsOneWidget);
    });

    testWidgets('versions_sheet_error_retry', (tester) async {
      final repo = _FakeCostingRepo()..error = const AppException('NETWORK_ERROR');
      await _openSheet(tester, repo: repo);
      expect(find.text('Không tải được lịch sử giá vốn'), findsOneWidget);
      expect(find.text('Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
      repo.error = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('342.000 đ/gói'), findsOneWidget);
    });
  });
}
