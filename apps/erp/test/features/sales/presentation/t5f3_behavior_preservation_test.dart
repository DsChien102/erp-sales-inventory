import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/pricing/data/customer_price_rule_repository.dart';
import 'package:erp/features/pricing/data/models.dart' as pricing;
import 'package:erp/features/sales/presentation/widgets/sales_order_line_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../partner/support/scripted_partner_repository.dart';
import '../../pricing/support/fake_customer_price_rule_repository.dart';
import '../support/compose_test_harness.dart';

Future<void> _pumpCompose(
  WidgetTester tester, {
  required Size size,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(buildComposeRouterApp());
  await tester.pumpAndSettle();
}

Future<void> _addProduct(
  WidgetTester tester, {
  required String keyword,
  required String productId,
}) async {
  await tester.enterText(
    find.byKey(const Key('input_compose_product_search')),
    keyword,
  );
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('card_compose_suggest_$productId')));
  await tester.pumpAndSettle();
  if (find.byKey(const Key('btn_sg03_unit_confirm')).evaluate().isNotEmpty) {
    await tester.tap(find.byKey(const Key('btn_sg03_unit_confirm')));
    await tester.pumpAndSettle();
  }
}

Future<void> _selectCustomer(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('btn_compose_select_customer')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('card_sg04_customer_partner-hung')));
  await tester.pumpAndSettle();
}

Future<void> _openPriceSheet(WidgetTester tester, {required bool wide}) async {
  if (wide) {
    final btn = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('btn_compose_line_discount_'),
    );
    await tester.tap(btn.first);
  } else {
    final row = find.byType(SalesOrderLineRow).first;
    await tester.drag(row, const Offset(-140, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Chiết khấu'));
  }
  await tester.pumpAndSettle();
}

Future<void> _enterPrice90000(WidgetTester tester, {required bool wide}) async {
  if (wide) {
    await tester.enterText(
      find.byKey(const Key('input_price_adjust_value')),
      '90000',
    );
    await tester.pump();
    return;
  }
  await tester.tap(find.byKey(const Key('input_price_adjust_value')));
  await tester.pumpAndSettle();
  for (var i = 0; i < 8; i++) {
    await tester.tap(find.text('⌫'));
    await tester.pump();
  }
  await tester.tap(find.text('9').last);
  await tester.pump();
  for (var i = 0; i < 4; i++) {
    await tester.tap(find.text('0').last);
    await tester.pump();
  }
  await tester.tap(find.text('Lưu'));
  await tester.pumpAndSettle();
}

void main() {
  late ComposeTestHarness harness;
  late ScriptedPartnerRepository partnerRepo;
  late FakeCustomerPriceRuleRepository ruleRepo;

  setUp(() async {
    harness = await ComposeTestHarness.register();
    partnerRepo = ScriptedPartnerRepository(onCall: composeTestPartnerScript);
    GetIt.instance.unregister<PartnerRepository>();
    GetIt.instance.registerSingleton<PartnerRepository>(partnerRepo);
    ruleRepo = FakeCustomerPriceRuleRepository();
    GetIt.instance.registerSingleton<CustomerPriceRuleRepository>(ruleRepo);
    harness.pricing.previewResponder = ({
      required String storeId,
      String? customerId,
      required String currencyCode,
      required int contextVersion,
      required DateTime effectiveAt,
      required List lines,
    }) async {
      final base = composeTestPricingPreview(
        storeId: storeId,
        customerId: customerId,
        currencyCode: currencyCode,
        contextVersion: contextVersion,
        effectiveAt: effectiveAt,
        lines: lines.cast(),
      );
      final typedLines = lines.cast<pricing.SalesPricingLineInput>();
      return pricing.SalesWorkingStatePricingPreviewDto(
        contextVersion: base.contextVersion,
        previewToken: base.previewToken,
        currencyCode: base.currencyCode,
        lines: [
          for (var i = 0; i < base.lines.length; i++)
            () {
              final line = base.lines[i];
              final input = typedLines[i];
              final manual = input.manualUnitPriceMinor;
              if (manual == null) return line;
              final qty = (input.quantityMicros ~/ 1000000).clamp(1, 999);
              return pricing.SalesPricingLinePreviewDto(
                localLineId: line.localLineId,
                appliedUnitPriceMinor: manual,
                discountMinor:
                    ((line.listPriceMinor ?? manual) - manual).clamp(0, 1 << 30),
                lineTotalMinor: manual * qty,
                sourceCode: 'MANUAL_OVERRIDE',
                listPriceMinor: line.listPriceMinor,
                floorPriceMinor: line.floorPriceMinor,
                warningCodes: const [],
                blockingCodes: const [],
              );
            }(),
        ],
      );
    };
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    final wide = size.width >= 1024;
    final tag = wide ? '1280' : '390';

    group('($tag)', () {
      testWidgets('t0_pick_customer_applies', (tester) async {
        await _pumpCompose(tester, size: size);
        await _addProduct(tester, keyword: 'amox', productId: 'product-amox');

        await tester.tap(find.byKey(const Key('btn_compose_select_customer')));
        await tester.pumpAndSettle();
        await tester
            .tap(find.byKey(const Key('card_sg04_customer_partner-hung')));
        await tester.pumpAndSettle();

        expect(find.text('Nguyễn Văn Hùng'), findsOneWidget);
        expect(harness.pricing.previewCalls.last.customerId, 'partner-hung');
      });

      testWidgets('t0_pick_walk_in', (tester) async {
        await _pumpCompose(tester, size: size);
        await _selectCustomer(tester);
        expect(find.text('Nguyễn Văn Hùng'), findsOneWidget);

        await tester.tap(find.byKey(const Key('btn_compose_select_customer')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('card_sg04_walk_in')));
        await tester.pumpAndSettle();

        expect(find.text('Khách lẻ'), findsOneWidget);
      });

      testWidgets('t0_picker_create_opens_form', (tester) async {
        await _pumpCompose(tester, size: size);

        await tester.tap(find.byKey(const Key('btn_compose_select_customer')));
        await tester.pumpAndSettle();
        expect(find.text('Chọn khách hàng'), findsOneWidget);

        await tester.tap(
          find.byKey(const Key('btn_sg04_open_create_customer_sheet')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Tạo nhanh khách hàng'), findsOneWidget);
        expect(find.text('Chọn khách hàng'), findsNothing);
      });

      testWidgets('t0_org_draft_has_type_and_tax', (tester) async {
        await _pumpCompose(tester, size: size);

        await tester.tap(find.byKey(const Key('btn_compose_create_customer')));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Tổ chức'));
        await tester.pumpAndSettle();

        if (find.byKey(const Key('btn_sg04_quick_more')).evaluate().isNotEmpty) {
          await tester.tap(find.byKey(const Key('btn_sg04_quick_more')));
          await tester.pumpAndSettle();
        }

        await tester.enterText(
          find.byKey(const Key('input_sg04_quick_name')),
          'Công ty Thú y Hoà Bình',
        );
        await tester.enterText(
          find.byKey(const Key('input_sg04_quick_phone')),
          '02839991234',
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'Ví dụ: 0101234567'),
          '0315678901',
        );
        await tester.enterText(
          find.widgetWithText(
            TextField,
            'Ví dụ: 123 Đường ABC, Quận XYZ, TP. HCM',
          ),
          '25 Nguyễn Thị Minh Khai, Quận 1',
        );
        await tester.pumpAndSettle();

        final submit = find.byKey(const Key('btn_sg04_quick_create_submit'));
        await tester.ensureVisible(submit);
        await tester.tap(submit);
        await tester.pumpAndSettle();

        final createCall = partnerRepo.callsOf('create').single;
        expect(createCall.args['partnerType'], PartnerType.organization);
        final org =
            createCall.args['organizationProfile'] as OrganizationProfileInput;
        expect(org.taxCode, '0315678901');
        expect(org.companyAddress, '25 Nguyễn Thị Minh Khai, Quận 1');
      });

      testWidgets('t0_discard_confirm', (tester) async {
        await _pumpCompose(tester, size: size);

        await tester.tap(find.byKey(const Key('btn_compose_create_customer')));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('input_sg04_quick_name')),
          'Nguyễn Văn A',
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('btn_sg04_quick_create_close')));
        await tester.pumpAndSettle();
        expect(find.text('Bỏ thay đổi chưa lưu?'), findsOneWidget);

        await tester.tap(find.text('Tiếp tục nhập'));
        await tester.pumpAndSettle();
        expect(find.text('Tạo nhanh khách hàng'), findsOneWidget);

        await tester.tap(find.byKey(const Key('btn_sg04_quick_create_close')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Bỏ thay đổi'));
        await tester.pumpAndSettle();

        expect(find.text('Tạo nhanh khách hàng'), findsNothing);
        expect(partnerRepo.callsOf('create'), isEmpty);
      });

      testWidgets('t0_price_below_floor_confirm_applies', (tester) async {
        harness.pricing.evaluateResponder = ({
          required String storeId,
          String? customerId,
          required String productId,
          required String productUnitId,
          required int quantityMicros,
          required String currencyCode,
          required int contextVersion,
          int? manualUnitPriceMinor,
          int? manualDiscountMinor,
          int? manualDiscountBasisPoints,
          required bool acknowledgeBelowFloor,
        }) async {
          return pricing.SalesManualPriceEvaluationDto(
            allowed: acknowledgeBelowFloor,
            requiresAcknowledgement: !acknowledgeBelowFloor,
            normalizedUnitPriceMinor: 90000,
            floorPriceMinor: 98000,
            canViewFloor: true,
            warningCodes: const ['BELOW_FLOOR'],
            blockingCode: null,
            message: null,
          );
        };

        await _pumpCompose(tester, size: size);
        await _addProduct(tester, keyword: 'amox', productId: 'product-amox');
        await _openPriceSheet(tester, wide: wide);
        await _enterPrice90000(tester, wide: wide);

        final applyBtn = find.byKey(const Key('btn_apply_price_adjust'));
        await tester.ensureVisible(applyBtn);
        await tester.pumpAndSettle();
        await tester.tap(applyBtn);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.text('Xác nhận giá dưới sàn?'), findsOneWidget);
        await tester.tap(find.text('Xác nhận áp dụng'));
        await tester.pumpAndSettle();

        expect(find.text('Đã áp dụng điều chỉnh giá'), findsOneWidget);
        expect(find.textContaining('90.000'), findsWidgets);
      });

      testWidgets('t0_price_below_floor_back_keeps_price', (tester) async {
        harness.pricing.evaluateResponder = ({
          required String storeId,
          String? customerId,
          required String productId,
          required String productUnitId,
          required int quantityMicros,
          required String currencyCode,
          required int contextVersion,
          int? manualUnitPriceMinor,
          int? manualDiscountMinor,
          int? manualDiscountBasisPoints,
          required bool acknowledgeBelowFloor,
        }) async {
          return pricing.SalesManualPriceEvaluationDto(
            allowed: acknowledgeBelowFloor,
            requiresAcknowledgement: !acknowledgeBelowFloor,
            normalizedUnitPriceMinor: 90000,
            floorPriceMinor: 98000,
            canViewFloor: true,
            warningCodes: const ['BELOW_FLOOR'],
            blockingCode: null,
            message: null,
          );
        };

        await _pumpCompose(tester, size: size);
        await _addProduct(tester, keyword: 'amox', productId: 'product-amox');
        await _openPriceSheet(tester, wide: wide);

        await tester.tap(find.byKey(const Key('btn_apply_price_adjust')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.text('Xác nhận giá dưới sàn?'), findsOneWidget);
        await tester.tap(find.text('Quay lại'));
        await tester.pumpAndSettle();

        expect(find.textContaining('125.000'), findsWidgets);
        expect(find.text('Đã áp dụng điều chỉnh giá'), findsNothing);
      });

      testWidgets('t0_price_overwrite_confirm', (tester) async {
        harness.pricing.evaluateResponder = ({
          required String storeId,
          String? customerId,
          required String productId,
          required String productUnitId,
          required int quantityMicros,
          required String currencyCode,
          required int contextVersion,
          int? manualUnitPriceMinor,
          int? manualDiscountMinor,
          int? manualDiscountBasisPoints,
          required bool acknowledgeBelowFloor,
        }) async {
          return const pricing.SalesManualPriceEvaluationDto(
            allowed: true,
            requiresAcknowledgement: false,
            normalizedUnitPriceMinor: 110000,
            floorPriceMinor: 98000,
            canViewFloor: true,
            warningCodes: [],
            blockingCode: null,
            message: null,
          );
        };

        await _pumpCompose(tester, size: size);
        await _selectCustomer(tester);
        await _addProduct(tester, keyword: 'amox', productId: 'product-amox');
        await _openPriceSheet(tester, wide: wide);

        await tester.tap(find.byKey(const Key('chk_save_private_price')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('btn_apply_price_adjust')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.text('Ghi đè giá riêng hiện có?'), findsOneWidget);
        await tester.tap(find.text('Ghi đè và áp dụng'));
        await tester.pumpAndSettle();

        expect(find.text('Đã lưu và áp dụng giá riêng'), findsOneWidget);
      });
    });
  }
}
