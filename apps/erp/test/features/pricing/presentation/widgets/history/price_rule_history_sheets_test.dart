import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/logic/price_rule_history_filter.dart';
import 'package:erp/features/pricing/presentation/widgets/price_rule_activity_detail_sheet.dart';
import 'package:erp/features/pricing/presentation/widgets/price_rule_history_filter_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/pricing_detail_dto_builder.dart';

void main() {
  final a5 = activityUpdated(
    id: 'a5',
    actor: 'Nguyễn Thị Lan',
    createdAt: DateTime.utc(2026, 10, 5, 3, 21), // 05/10/2026 10:21 ICT
    oldPrice: 110000,
    newPrice: 105000,
    oldFrom: '2026-07-01',
    newFrom: '2026-07-01',
    oldTo: null,
    newTo: null,
    reason: 'Theo hợp đồng đại lý Q4',
  );
  final a1 = activityCreated(
    id: 'a1',
    actor: 'Nguyễn Thị Lan',
    createdAt: DateTime.utc(2026, 7, 1, 1, 0),
    newPrice: 115000,
    newFrom: '2026-07-01',
    newTo: '2026-12-31',
    reason: null,
  );
  final a3 = activityDisabled(
    id: 'a3',
    actor: 'Trần Minh Đức',
    createdAt: DateTime.utc(2026, 9, 2, 9, 40),
    reason: 'Khách tạm ngưng nhập hàng',
  );

  group('PriceRuleHistorySheets', () {
    testWidgets('filter sheet groups', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => VButton(
                label: 'Open',
                onPressed: () {
                  PriceRuleHistoryFilterSheet.show(
                    context,
                    type: PriceRuleHistoryType.all,
                    time: PriceRuleHistoryTime.all,
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Bộ lọc lịch sử'), findsOneWidget);
      expect(find.text('Loại hoạt động'), findsOneWidget);
      expect(find.text('Thời gian'), findsOneWidget);
      expect(find.text('Người thực hiện'), findsNothing);
      expect(find.byType(VChip), findsNWidgets(9)); // 5 + 4
    });

    testWidgets('filter sheet apply and reset', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      ({PriceRuleHistoryType type, PriceRuleHistoryTime time})? result;

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => VButton(
                label: 'Open',
                onPressed: () async {
                  result = await PriceRuleHistoryFilterSheet.show(
                    context,
                    type: PriceRuleHistoryType.all,
                    time: PriceRuleHistoryTime.all,
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(VChip, 'Sửa giá'));
      await tester.tap(find.widgetWithText(VChip, '30 ngày gần đây'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Áp dụng'));
      await tester.pumpAndSettle();

      expect(
        result,
        (
          type: PriceRuleHistoryType.updated,
          time: PriceRuleHistoryTime.days30,
        ),
      );

      // Reopen with selected and tap Đặt lại
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => VButton(
                label: 'Open2',
                onPressed: () async {
                  result = await PriceRuleHistoryFilterSheet.show(
                    context,
                    type: PriceRuleHistoryType.updated,
                    time: PriceRuleHistoryTime.days30,
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open2'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Đặt lại'));
      await tester.pumpAndSettle();

      expect(
        result,
        (
          type: PriceRuleHistoryType.all,
          time: PriceRuleHistoryTime.all,
        ),
      );
    });

    testWidgets('activity sheet updated', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: PriceRuleActivityDetailSheet(activity: a5),
          ),
        ),
      );

      expect(find.text('Sửa giá riêng'), findsOneWidget);
      expect(find.text('05/10/2026 10:21 · Nguyễn Thị Lan'), findsOneWidget);
      expect(find.text('Nguồn: Tạo thủ công'), findsOneWidget);
      expect(find.text('Giá riêng'), findsOneWidget);
      expect(find.text('110.000đ'), findsOneWidget);
      expect(find.text('105.000đ'), findsOneWidget);
      expect(find.text('Theo hợp đồng đại lý Q4'), findsOneWidget);
      expect(find.text('Chênh lệch giá sàn'), findsNothing);
    });

    testWidgets('activity sheet created', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: PriceRuleActivityDetailSheet(activity: a1),
          ),
        ),
      );

      expect(find.text('Ngày bắt đầu'), findsOneWidget);
      expect(find.text('—'), findsAtLeastNWidgets(1));
      expect(find.text('01/07/2026'), findsAtLeastNWidgets(1));
      final noNoteText = tester.widget<Text>(find.text('Không có ghi chú'));
      expect(noNoteText.style?.fontStyle, FontStyle.italic);
    });

    testWidgets('sheet hides compare for disabled', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: PriceRuleActivityDetailSheet(activity: a3),
          ),
        ),
      );

      expect(find.text('So sánh trước / sau'), findsNothing);
      expect(find.text('Khách tạm ngưng nhập hàng'), findsOneWidget);
    });

    testWidgets('sensitive banner per activity', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final hidden = activityUpdated(id: 'h', sensitiveValuesHidden: true);
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: PriceRuleActivityDetailSheet(activity: hidden),
          ),
        ),
      );
      expect(find.text('Quyền hạn chế'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: PriceRuleActivityDetailSheet(activity: a5),
          ),
        ),
      );
      expect(find.text('Quyền hạn chế'), findsNothing);
    });

    testWidgets('view rule detail', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      var calls = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => VButton(
                label: 'Open',
                onPressed: () {
                  PriceRuleActivityDetailSheet.show(
                    context: context,
                    activity: a5,
                    onViewRuleDetail: () => calls++,
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Xem chi tiết giá riêng >'));
      await tester.tap(find.text('Xem chi tiết giá riêng >'));
      await tester.pumpAndSettle();

      expect(find.byType(PriceRuleActivityDetailSheet), findsNothing);
      expect(calls, 1);
    });
  });
}
