import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_form_state.dart';
import 'package:erp/features/pricing/presentation/routing/pricing_subroute_page.dart';
import 'package:erp/features/pricing/presentation/widgets/form/price_rule_form_prompts.dart';
import 'package:erp/features/pricing/presentation/widgets/form/price_rule_overwrite_dialog.dart';
import 'package:erp/features/pricing/presentation/widgets/price_rule_save_confirm_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host({
  required bool isDialog,
  required VoidCallback Function(BuildContext) onTrigger,
}) {
  return MaterialApp(
    theme: VTheme.lightTheme,
    home: PricingSubrouteScope(
      isDialog: isDialog,
      maxWidth: 640,
      child: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: onTrigger(context),
            child: const Text('OPEN'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  Future<void> setSize(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('overwrite dialog compares rules', (tester) async {
    await setSize(tester, const Size(1280, 800));
    bool? confirmed;
    await tester.pumpWidget(
      _host(
        isDialog: true,
        onTrigger: (ctx) => () async {
          confirmed = await confirmPriceRuleOverwrite(
            ctx,
            summary: PriceRuleOverwriteSummary(
              customerName: 'Công ty TNHH Thú y An Phát',
              productName: 'Amoxicillin 500mg',
              unitName: 'Hộp',
              conflict: PriceRuleConflictDto(
                id: 'r-old',
                priceMinor: 100000,
                currencyCode: 'VND',
                effectiveFrom: DateTime.utc(2026, 7, 1),
                effectiveTo: null,
                derivedStatus: CustomerPriceRuleDerivedStatus.disabled,
              ),
              newPriceMinor: 105000,
              currencyCode: 'VND',
              newFrom: DateTime.utc(2026, 11, 22),
              newTo: null,
              mode: PriceRuleFormMode.create,
            ),
          );
        },
      ),
    );

    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('price_rule_overwrite_dialog')),
      findsOneWidget,
    );
    expect(find.text('Đã tắt'), findsOneWidget);
    final oldPrice = tester.widget<Text>(find.text('100.000đ'));
    expect(oldPrice.style?.decoration, TextDecoration.lineThrough);
    expect(
      find.text('Hiệu lực: 01/07/2026 – Không giới hạn'),
      findsOneWidget,
    );
    expect(find.text('Giá mới'), findsOneWidget);
    expect(find.text('105.000đ'), findsOneWidget);
    expect(find.text('Amoxicillin 500mg · Hộp'), findsOneWidget);

    await tester.tap(find.text('Ghi đè & Lưu'));
    await tester.pumpAndSettle();
    expect(confirmed, isTrue);
  });

  testWidgets('overwrite without conflict data', (tester) async {
    await setSize(tester, const Size(1280, 800));
    bool? confirmed;
    await tester.pumpWidget(
      _host(
        isDialog: true,
        onTrigger: (ctx) => () async {
          confirmed = await confirmPriceRuleOverwrite(
            ctx,
            summary: PriceRuleOverwriteSummary(
              customerName: 'Công ty TNHH Thú y An Phát',
              productName: 'Amoxicillin 500mg',
              unitName: 'Hộp',
              conflict: null,
              newPriceMinor: 105000,
              currencyCode: 'VND',
              newFrom: DateTime.utc(2026, 11, 22),
              newTo: null,
              mode: PriceRuleFormMode.create,
            ),
          );
        },
      ),
    );

    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();

    expect(find.text('Giá mới'), findsNothing);
    expect(
      find.text('Bạn có chắc muốn tự động ghi đè giá riêng này?'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Tạo giá riêng này sẽ tự động ghi đè'),
      findsOneWidget,
    );

    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(confirmed, isFalse);
  });

  testWidgets('overwrite edit note text', (tester) async {
    await setSize(tester, const Size(1280, 800));
    await tester.pumpWidget(
      _host(
        isDialog: true,
        onTrigger: (ctx) => () {
          confirmPriceRuleOverwrite(
            ctx,
            summary: PriceRuleOverwriteSummary(
              customerName: 'Công ty TNHH Thú y An Phát',
              productName: 'Amoxicillin 500mg',
              unitName: 'Hộp',
              conflict: null,
              newPriceMinor: 105000,
              currencyCode: 'VND',
              newFrom: DateTime.utc(2026, 11, 22),
              newTo: null,
              mode: PriceRuleFormMode.edit,
            ),
          );
        },
      ),
    );

    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Cập nhật thời gian hiệu lực này sẽ tự động ghi đè'),
      findsOneWidget,
    );
  });

  testWidgets('leave dialog stack', (tester) async {
    await setSize(tester, const Size(1280, 800));
    bool? leave;
    await tester.pumpWidget(
      _host(
        isDialog: true,
        onTrigger: (ctx) => () async {
          leave = await confirmPriceRuleLeave(ctx);
        },
      ),
    );

    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();

    final dlgRect = tester.getRect(
      find.byKey(const Key('price_rule_leave_dialog')),
    );
    expect(dlgRect.width, closeTo(340, 1));
    final stayRect = tester.getRect(find.text('Ở lại chỉnh sửa'));
    final leaveRect = tester.getRect(find.text('Rời khỏi'));
    expect(stayRect.top, lessThan(leaveRect.top));

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(leave, isFalse);

    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rời khỏi'));
    await tester.pumpAndSettle();
    expect(leave, isTrue);
  });

  testWidgets('save confirm cards', (tester) async {
    await setSize(tester, const Size(1280, 800));
    ({bool confirmed, String? changeReason})? result;
    await tester.pumpWidget(
      _host(
        isDialog: true,
        onTrigger: (ctx) => () async {
          result = await confirmPriceRuleSave(
            ctx,
            oldPriceLabel: '105.000đ',
            newPriceLabel: '99.000đ',
            oldFromLabel: '22/11/2026',
            newFromLabel: '22/11/2026',
            oldToLabel: 'Không giới hạn',
            newToLabel: 'Không giới hạn',
            showOverwriteWarning: false,
          );
        },
      ),
    );

    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('price_rule_save_confirm_dialog')),
      findsOneWidget,
    );
    expect(find.text('Hiện tại'), findsOneWidget);
    expect(find.text('105.000đ'), findsOneWidget);
    expect(find.text('Sau khi lưu'), findsOneWidget);
    expect(find.text('99.000đ'), findsOneWidget);
    expect(find.text('Đến ngày: Không giới hạn'), findsNWidgets(2));
    expect(find.textContaining('Lưu ý tự động ghi đè.'), findsNothing);

    await tester.enterText(find.byType(TextField), 'HĐ');
    await tester.pump();
    expect(find.text('2/200'), findsOneWidget);

    await tester.tap(find.text('Lưu thay đổi'));
    await tester.pumpAndSettle();
    expect(result?.confirmed, isTrue);
    expect(result?.changeReason, 'HĐ');
  });

  testWidgets('save confirm date note', (tester) async {
    await setSize(tester, const Size(1280, 800));
    await tester.pumpWidget(
      _host(
        isDialog: true,
        onTrigger: (ctx) => () {
          confirmPriceRuleSave(
            ctx,
            oldPriceLabel: '105.000đ',
            newPriceLabel: '105.000đ',
            oldFromLabel: '22/11/2026',
            newFromLabel: '22/11/2026',
            oldToLabel: 'Không giới hạn',
            newToLabel: '31/12/2026',
            showOverwriteWarning: true,
          );
        },
      ),
    );

    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Lưu ý tự động ghi đè.'), findsOneWidget);
  });

  testWidgets('save confirm from changed', (tester) async {
    await setSize(tester, const Size(1280, 800));
    await tester.pumpWidget(
      _host(
        isDialog: true,
        onTrigger: (ctx) => () {
          confirmPriceRuleSave(
            ctx,
            oldPriceLabel: '105.000đ',
            newPriceLabel: '105.000đ',
            oldFromLabel: '22/11/2026',
            newFromLabel: '01/12/2026',
            oldToLabel: 'Không giới hạn',
            newToLabel: 'Không giới hạn',
            showOverwriteWarning: true,
          );
        },
      ),
    );

    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();

    expect(find.text('Từ ngày: 22/11/2026'), findsOneWidget);
    expect(find.text('Từ ngày: 01/12/2026'), findsOneWidget);
    expect(find.textContaining('Lưu ý tự động ghi đè.'), findsOneWidget);
  });

  testWidgets('save confirm reason limit', (tester) async {
    await setSize(tester, const Size(1280, 800));
    await tester.pumpWidget(
      _host(
        isDialog: true,
        onTrigger: (ctx) => () {
          confirmPriceRuleSave(
            ctx,
            oldPriceLabel: '105.000đ',
            newPriceLabel: '99.000đ',
            oldFromLabel: '22/11/2026',
            newFromLabel: '22/11/2026',
            oldToLabel: 'Không giới hạn',
            newToLabel: 'Không giới hạn',
            showOverwriteWarning: false,
          );
        },
      ),
    );

    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'a' * 250);
    await tester.pump();
    expect(find.text('200/200'), findsOneWidget);
  });

  testWidgets('narrow uses existing sheets', (tester) async {
    await setSize(tester, const Size(390, 844));
    await tester.pumpWidget(
      _host(
        isDialog: false,
        onTrigger: (ctx) => () {
          confirmPriceRuleLeave(ctx);
        },
      ),
    );
    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
    expect(find.text('Rời khỏi màn hình?'), findsOneWidget);
    expect(find.byKey(const Key('price_rule_leave_dialog')), findsNothing);
    await tester.tap(find.text('Ở lại chỉnh sửa'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      _host(
        isDialog: false,
        onTrigger: (ctx) => () {
          confirmPriceRuleSave(
            ctx,
            oldPriceLabel: '105.000đ',
            newPriceLabel: '99.000đ',
            oldFromLabel: '22/11/2026',
            newFromLabel: '22/11/2026',
            oldToLabel: 'Không giới hạn',
            newToLabel: 'Không giới hạn',
            showOverwriteWarning: false,
          );
        },
      ),
    );
    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
    expect(find.byType(PriceRuleSaveConfirmSheet), findsOneWidget);
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      _host(
        isDialog: false,
        onTrigger: (ctx) => () {
          pickPriceRuleEffectiveTo(
            ctx,
            current: null,
            minDate: DateTime.utc(2026, 11, 22),
          );
        },
      ),
    );
    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
    expect(find.text('Chọn ngày cụ thể'), findsOneWidget);
  });
}
