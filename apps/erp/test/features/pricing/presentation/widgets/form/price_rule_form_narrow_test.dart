import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/logic/price_rule_form_state.dart';
import 'package:erp/features/pricing/presentation/widgets/form/price_rule_form_narrow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrapNarrow(
  PriceRuleFormEditing form, {
  TextEditingController? priceController,
  TextEditingController? noteController,
  VoidCallback? onBack,
  VoidCallback? onCancel,
  VoidCallback? onSave,
  VoidCallback? onPickCustomer,
  VoidCallback? onPickProductUnit,
  VoidCallback? onPickFrom,
  VoidCallback? onPickTo,
  VoidCallback? onReload,
  ValueChanged<String>? onViewConflict,
  ValueChanged<int?>? onPriceChanged,
  ValueChanged<String>? onNoteChanged,
  double textScale = 1.0,
}) {
  final pCtrl =
      priceController ??
      TextEditingController(
        text: form.rulePriceMinor != null ? '${form.rulePriceMinor}' : '',
      );
  final nCtrl = noteController ?? TextEditingController(text: form.note ?? '');
  return MaterialApp(
    theme: VTheme.lightTheme,
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(390, 844),
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(
        body: PriceRuleFormNarrow(
          form: form,
          priceController: pCtrl,
          noteController: nCtrl,
          onBack: onBack ?? () {},
          onCancel: onCancel ?? () {},
          onSave: onSave ?? () {},
          onPickCustomer: onPickCustomer ?? () {},
          onPickProductUnit: onPickProductUnit ?? () {},
          onPickFrom: onPickFrom ?? () {},
          onPickTo: onPickTo ?? () {},
          onReload: onReload ?? () {},
          onViewConflict: onViewConflict ?? (_) {},
          onPriceChanged: onPriceChanged ?? (_) {},
          onNoteChanged: onNoteChanged ?? (_) {},
        ),
      ),
    ),
  );
}

PriceRuleFormEditing _filledForm({
  int? priceMinor = 105000,
  int? listMinor = 115741,
  int? floorMinor = 90741,
  bool floorHidden = false,
  String? conflictingRuleId,
  bool hasStateChanged = false,
  bool isSubmitting = false,
  String? note,
  PriceRuleFormMode mode = PriceRuleFormMode.create,
  bool isDirty = true,
  String? updatedByName,
  DateTime? updatedAt,
}) {
  return PriceRuleFormEditing(
    mode: mode,
    customerId: 'cust-uuid-1234',
    customerName: 'Công ty TNHH Thú y An Phát',
    productId: 'prod-1',
    productName: 'Amoxicillin 500mg',
    productUnitId: 'unit-1',
    productUnitName: 'Hộp',
    rulePriceMinor: priceMinor,
    effectiveFrom: DateTime.utc(2026, 11, 22),
    effectiveTo: null,
    listPriceMinor: listMinor,
    floorPriceMinor: floorMinor,
    floorPriceHidden: floorHidden,
    conflictingRuleId: conflictingRuleId,
    hasStateChanged: hasStateChanged,
    isSubmitting: isSubmitting,
    note: note,
    isDirty: isDirty,
    updatedByName: updatedByName,
    updatedAt: updatedAt,
  );
}

void main() {
  Future<void> setSize(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('new: hints, single product-unit line, default from', (
    tester,
  ) async {
    await setSize(tester, const Size(390, 844));
    final form = PriceRuleFormEditing(
      mode: PriceRuleFormMode.create,
      effectiveFrom: DateTime.utc(2026, 11, 22),
    );
    await tester.pumpWidget(_wrapNarrow(form));

    expect(find.text('Tạo giá riêng'), findsOneWidget);
    expect(find.text('Chọn khách hàng'), findsOneWidget);
    expect(find.text('Chọn sản phẩm và đơn vị bán'), findsOneWidget);
    expect(find.text('Từ ngày *'), findsOneWidget);
    expect(find.text('22/11/2026'), findsOneWidget);
    expect(find.text('Đến ngày'), findsOneWidget);
    expect(find.text('Không giới hạn'), findsOneWidget);

    final saveBtn = tester.widget<VButton>(
      find.byKey(const Key('btn_price_rule_form_save')),
    );
    expect(saveBtn.onPressed, isNull);
  });

  testWidgets('product without unit text', (tester) async {
    await setSize(tester, const Size(390, 844));
    final form = PriceRuleFormEditing(
      mode: PriceRuleFormMode.create,
      customerId: 'c1',
      customerName: 'Công ty TNHH Thú y An Phát',
      productId: 'p1',
      productName: 'Amoxicillin 500mg',
      effectiveFrom: DateTime.utc(2026, 11, 22),
    );
    await tester.pumpWidget(_wrapNarrow(form));

    expect(find.text('Amoxicillin 500mg · chưa chọn đơn vị'), findsOneWidget);
  });

  testWidgets('filled: comparisons signed', (tester) async {
    await setSize(tester, const Size(390, 844));
    await tester.pumpWidget(_wrapNarrow(_filledForm()));

    expect(find.text('115.741đ'), findsOneWidget);
    expect(find.text('90.741đ'), findsOneWidget);

    final listDiffText = tester.widget<Text>(find.text('−10.741đ (−9,3%)'));
    final floorDiffText = tester.widget<Text>(find.text('+14.259đ (+15,7%)'));
    final ctx = tester.element(find.text('−10.741đ (−9,3%)'));
    expect(listDiffText.style?.color, ctx.vColors.textSecondary);
    expect(floorDiffText.style?.color, ctx.vColors.textBrand);
  });

  testWidgets('missing floor shows dash', (tester) async {
    await setSize(tester, const Size(390, 844));
    await tester.pumpWidget(_wrapNarrow(_filledForm(floorHidden: true)));

    expect(find.text('Giá sàn'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(find.text('So với giá sàn'), findsNothing);
  });

  testWidgets('below floor in block', (tester) async {
    await setSize(tester, const Size(390, 844));
    await tester.pumpWidget(_wrapNarrow(_filledForm(priceMinor: 85000)));

    expect(find.textContaining('Thấp hơn giá sàn.'), findsOneWidget);
    expect(find.text('Giá riêng thấp hơn giá sàn'), findsNothing);

    final priceCard = tester.widget<Container>(
      find.byKey(const Key('price_rule_narrow_price_card')),
    );
    final dec = priceCard.decoration! as BoxDecoration;
    final ctx = tester.element(find.byKey(const Key('price_rule_narrow_price_card')));
    expect((dec.border! as Border).top.color, ctx.vColors.danger);
  });

  testWidgets('conflict note above dates', (tester) async {
    await setSize(tester, const Size(390, 844));
    String? viewed;
    await tester.pumpWidget(
      _wrapNarrow(
        _filledForm(conflictingRuleId: 'rA'),
        onViewConflict: (id) => viewed = id,
      ),
    );

    final conflictRect = tester.getRect(
      find.text('Lưu ý tự động ghi đè giá trùng'),
    );
    final fromRect = tester.getRect(
      find.byKey(const Key('btn_price_rule_effective_from')),
    );
    expect(conflictRect.top, lessThan(fromRect.top));

    await tester.tap(find.byKey(const Key('btn_price_rule_view_conflict')));
    expect(viewed, 'rA');
  });

  testWidgets('stale note with reload', (tester) async {
    await setSize(tester, const Size(390, 844));
    var reloaded = false;
    await tester.pumpWidget(
      _wrapNarrow(
        _filledForm(mode: PriceRuleFormMode.edit, hasStateChanged: true),
        onReload: () => reloaded = true,
      ),
    );

    expect(find.text('Dữ liệu đã thay đổi'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_price_rule_form_reload')));
    expect(reloaded, isTrue);

    final saveBtn = tester.widget<VButton>(
      find.byKey(const Key('btn_price_rule_form_save')),
    );
    expect(saveBtn.onPressed, isNull);
  });

  testWidgets('edit: read only lines, no uuid, updated line', (tester) async {
    await setSize(tester, const Size(390, 844));
    await tester.pumpWidget(
      _wrapNarrow(
        _filledForm(
          mode: PriceRuleFormMode.edit,
          isDirty: false,
          updatedByName: 'Nguyễn Thị Lan',
          updatedAt: DateTime(2026, 10, 5, 10, 21),
        ),
      ),
    );

    expect(find.text('Sửa giá riêng'), findsOneWidget);
    expect(find.text('cust-uuid-1234'), findsNothing);
    expect(
      find.byWidgetPredicate(
        (w) => w is VIcon && w.icon == VIcons.chevronRight,
      ),
      findsNothing,
    );
    expect(
      find.text('Cập nhật gần nhất bởi Nguyễn Thị Lan · 05/10/2026 · 10:21'),
      findsOneWidget,
    );
  });

  testWidgets('note counter', (tester) async {
    await setSize(tester, const Size(390, 844));
    const note = 'Theo hợp đồng đại lý Q4';
    await tester.pumpWidget(_wrapNarrow(_filledForm(note: note)));

    expect(find.text('${note.characters.length}/500'), findsOneWidget);
  });

  testWidgets('submitting', (tester) async {
    await setSize(tester, const Size(390, 844));
    await tester.pumpWidget(_wrapNarrow(_filledForm(isSubmitting: true)));

    expect(find.text('Đang lưu...'), findsOneWidget);
    final cancelBtn = tester.widget<VButton>(
      find.byKey(const Key('btn_price_rule_form_cancel')),
    );
    expect(cancelBtn.onPressed, isNull);
  });

  testWidgets('text scale 2.0 at 320 no overflow', (tester) async {
    await setSize(tester, const Size(320, 844));
    await tester.pumpWidget(
      _wrapNarrow(
        _filledForm(
          priceMinor: 2147483647,
          conflictingRuleId: 'rA',
          hasStateChanged: true,
          note: 'Ghi chú dài nhiều dòng để kiểm tra không bị tràn chữ ở khổ hẹp 320px với tỷ lệ chữ 2.0.',
        ),
        textScale: 2.0,
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
