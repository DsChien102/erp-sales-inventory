import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/costing/costing_repository.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/presentation/costing/cost_versions_dialog.dart';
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

Future<void> _openDialog(
  WidgetTester tester, {
  required _FakeCostingRepo repo,
  String productId = 'rc',
  String name = 'Royal Canin Mini Adult 2kg',
  String code = 'SP-000031',
  String uom = 'gói',
  CostMethod method = CostMethod.moving,
  ValueChanged<String?>? onResult,
}) async {
  tester.view.physicalSize = const Size(1280, 800);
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
              final r = await showCostVersionsDialog(
                context,
                productId: productId,
                name: name,
                code: code,
                uom: uom,
                method: method,
              );
              onResult?.call(r);
            },
            child: const Text('Mở hộp lịch sử'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Mở hộp lịch sử'));
  if (repo.completer != null) {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  } else {
    await tester.pumpAndSettle();
  }
}

void main() {
  group('CostVersionsDialog (1280x800)', () {
    testWidgets('versions_dialog_list', (tester) async {
      String? picked;
      await _openDialog(
        tester,
        repo: _FakeCostingRepo(),
        onResult: (r) => picked = r,
      );

      expect(find.text('Lịch sử giá vốn'), findsOneWidget);
      expect(
        find.text('Royal Canin Mini Adult 2kg · SP-000031 · giá vốn chính thức theo gói'),
        findsOneWidget,
      );
      expect(find.text('Giá vốn / gói'), findsOneWidget);
      expect(find.text('Cập nhật giữa kỳ 10/2026'), findsOneWidget);
      expect(find.text('GV-2610-G'), findsOneWidget);
      expect(find.text('Đang dùng'), findsOneWidget);
      expect(find.text('Đóng'), findsOneWidget);

      await tester.tap(find.text('Cập nhật giữa kỳ 10/2026'));
      await tester.pumpAndSettle();
      expect(picked, 'run-2610-g');
    });

    testWidgets('versions_dialog_row_no_run_id_disabled', (tester) async {
      final repo = _FakeCostingRepo()
        ..result = CostVersionList(
          productId: 'rc',
          name: 'Royal Canin',
          uom: 'gói',
          versions: [
            CostVersion(
              versionId: 'v1',
              unitCost: 342000,
              method: CostMethod.moving,
              runCode: 'GV-2610-C',
              publishedAt: DateTime(2026, 11, 3),
            ),
          ],
        );
      await _openDialog(tester, repo: repo);
      expect(find.text('GV-2610-C'), findsNWidgets(2)); // runTitleWeb + runCode
      expect(find.byKey(const Key('cost_version_chevron_0')), findsNothing);
    });

    // Chưa công bố lần nào thì giá tạm luôn là liên hoàn, kể cả khi chọn cuối kỳ.
    for (final method in CostMethod.values) {
      testWidgets('versions_dialog_empty_${method.name}', (tester) async {
        await _openDialog(
          tester,
          repo: _FakeCostingRepo()..result = t7f2CostVersionsEmptyNob(),
          productId: 'nob',
          name: 'Nobivac DHPPi',
          code: 'SP-000184',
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

    testWidgets('versions_dialog_error_retry', (tester) async {
      final repo = _FakeCostingRepo()..error = const AppException('NETWORK_ERROR');
      await _openDialog(tester, repo: repo);
      expect(find.text('Không tải được lịch sử giá vốn'), findsOneWidget);
      expect(find.text('Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
      repo.error = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('342.000 đ'), findsOneWidget);
    });
  });
}
