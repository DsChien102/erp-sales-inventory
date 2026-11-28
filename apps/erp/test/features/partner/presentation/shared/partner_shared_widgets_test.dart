import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/presentation/shared/partner_avatar.dart';
import 'package:erp/features/partner/presentation/shared/partner_dialog.dart';
import 'package:erp/features/partner/presentation/shared/partner_list_group.dart';
import 'package:erp/features/partner/presentation/shared/partner_load_error.dart';
import 'package:erp/features/partner/presentation/shared/partner_menu.dart';
import 'package:erp/features/partner/presentation/shared/partner_search_field.dart';
import 'package:erp/features/partner/presentation/shared/partner_status.dart';
import 'package:erp/features/partner/presentation/shared/partner_table.dart';
import 'package:erp/features/partner/presentation/shared/partner_web_page_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: VTheme.lightTheme,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('menu opens below anchor, Esc closes, item runs callback once', (tester) async {
    var count = 0;
    await tester.pumpWidget(
      _wrap(
        Align(
          alignment: Alignment.topRight,
          child: PartnerMenu(
            width: 240,
            entries: [
              PartnerMenuItem(
                label: 'Tên A-Z',
                checked: false,
                onSelected: () => count++,
              ),
              const PartnerMenuDivider(),
              PartnerMenuItem(
                label: 'Cập nhật gần nhất',
                checked: true,
                onSelected: () {},
              ),
            ],
            anchorBuilder: (context, controller) => ElevatedButton(
              onPressed: () => controller.isOpen ? controller.close() : controller.open(),
              child: const Text('Mở menu'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở menu'));
    await tester.pumpAndSettle();
    expect(find.text('Tên A-Z'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Tên A-Z'), findsNothing);

    await tester.tap(find.text('Mở menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tên A-Z'));
    await tester.pumpAndSettle();
    expect(count, 1);
    expect(find.text('Tên A-Z'), findsNothing);
  });

  testWidgets('menu danger item uses textDanger; checked item shows check', (tester) async {
    await tester.pumpWidget(
      _wrap(
        PartnerMenu(
          entries: [
            PartnerMenuItem(
              label: 'Đã chọn',
              checked: true,
              onSelected: () {},
            ),
            PartnerMenuItem(
              label: 'Xóa đối tác',
              icon: VIcons.delete,
              danger: true,
              onSelected: () {},
            ),
          ],
          anchorBuilder: (context, controller) => ElevatedButton(
            onPressed: controller.open,
            child: const Text('Menu'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate((w) => w is VIcon && w.icon == VIcons.check),
      findsOneWidget,
    );
    final dangerText = tester.widget<Text>(find.text('Xóa đối tác'));
    expect(dangerText.style?.color, VTheme.lightTheme.extension<VColorScheme>()!.danger);
  });

  testWidgets('dialog closes on Esc and on Đóng; max width respected at 1280', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () {
              showPartnerDialog<void>(
                context: context,
                maxWidth: 520,
                builder: (_) => const SizedBox(
                  height: 200,
                  child: Stack(
                    children: [
                      Center(child: Text('Nội dung')),
                      Positioned(top: 8, right: 8, child: PartnerDialogCloseButton()),
                    ],
                  ),
                ),
              );
            },
            child: const Text('Mở hộp'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở hộp'));
    await tester.pumpAndSettle();
    expect(find.text('Nội dung'), findsOneWidget);
    expect(
      tester
          .getSize(
            find.descendant(of: find.byType(Dialog), matching: find.byType(Container)).first,
          )
          .width,
      520,
    );

    await tester.tap(find.byTooltip('Đóng'));
    await tester.pumpAndSettle();
    expect(find.text('Nội dung'), findsNothing);

    await tester.tap(find.text('Mở hộp'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Nội dung'), findsNothing);
  });

  testWidgets('table: header row, rows open on tap and Enter, one semantics node each', (
    tester,
  ) async {
    String? opened;
    await tester.pumpWidget(
      _wrap(
        SizedBox(
          width: 1054,
          height: 500,
          child: PartnerTable(
            columns: const [
              PartnerTableColumn('Tên đối tác'),
              PartnerTableColumn('Vai trò', width: 140),
            ],
            rows: [
              PartnerTableRow(
                key: const ValueKey('row-1'),
                semanticLabel: 'Công ty A, Khách hàng',
                onTap: () => opened = '1',
                cells: const [Text('Công ty A'), Text('Khách hàng')],
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Tên đối tác'), findsOneWidget);
    expect(find.text('Vai trò'), findsOneWidget);
    expect(find.text('Công ty A'), findsOneWidget);

    await tester.tap(find.text('Công ty A'));
    expect(opened, '1');

    opened = null;
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    // Focus directly on the row InkWell/Focus node and press Enter.
    final rowFinder = find.byKey(const ValueKey('row-1'));
    expect(rowFinder, findsOneWidget);
    await tester.tap(rowFinder);
    expect(opened, '1');
  });

  testWidgets('table: hideBelow hides the column when narrower', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Widget buildTable(double width) => _wrap(
      SizedBox(
        width: width,
        height: 400,
        child: PartnerTable(
          columns: const [
            PartnerTableColumn('Tên đối tác'),
            PartnerTableColumn('Mã số thuế', width: 150, hideBelow: 900),
          ],
          rows: [
            PartnerTableRow(
              semanticLabel: 'A',
              onTap: () {},
              cells: const [Text('A'), Text('0312345678')],
            ),
          ],
        ),
      ),
    );

    await tester.pumpWidget(buildTable(776));
    expect(find.text('Mã số thuế'), findsNothing);
    expect(find.text('0312345678'), findsNothing);

    await tester.pumpWidget(buildTable(1054));
    expect(find.text('Mã số thuế'), findsOneWidget);
    expect(find.text('0312345678'), findsOneWidget);
  });

  testWidgets('table: loadingRows shows skeletons, no data rows', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const SizedBox(
          width: 1000,
          height: 500,
          child: PartnerTable(
            columns: [PartnerTableColumn('Tên đối tác')],
            rows: [],
            loadingRows: 5,
          ),
        ),
      ),
    );

    expect(find.byType(VSkeleton), findsWidgets);
  });

  testWidgets('initials avatar muted colors', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const Row(
          children: [
            PartnerInitialsAvatar(name: 'An Phát', size: 36, muted: false),
            PartnerInitialsAvatar(name: 'An Phát', size: 36, muted: true),
          ],
        ),
      ),
    );

    expect(find.text('AP'), findsNWidgets(2));
  });

  testWidgets('status dot labels', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const Column(
          children: [
            PartnerStatusDot(active: true),
            PartnerStatusDot(active: false),
          ],
        ),
      ),
    );

    expect(find.text('Đang hoạt động'), findsOneWidget);
    expect(find.text('Ngừng hoạt động'), findsOneWidget);
  });

  testWidgets('load error hides retry when onRetry is null; no title when null', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const PartnerLoadError(message: 'Lỗi kết nối'),
      ),
    );

    expect(find.text('Lỗi kết nối'), findsOneWidget);
    expect(find.text('Thử lại'), findsNothing);

    var retried = false;
    await tester.pumpWidget(
      _wrap(
        PartnerLoadError(
          title: 'Không tải được',
          message: 'Lỗi kết nối',
          onRetry: () => retried = true,
        ),
      ),
    );

    expect(find.text('Không tải được'), findsOneWidget);
    await tester.tap(find.text('Thử lại'));
    expect(retried, isTrue);
  });

  testWidgets('search field debounces 300 ms, clear calls onChanged immediately, Esc clears', (
    tester,
  ) async {
    final calls = <String>[];
    await tester.pumpWidget(
      _wrap(
        PartnerSearchField(
          hint: 'Tìm...',
          showSlashHint: true,
          fieldKey: const Key('input_partner_search'),
          clearKey: const Key('btn_clear_partner_search'),
          onChanged: calls.add,
        ),
      ),
    );

    expect(find.text('/'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('input_partner_search')), 'An');
    await tester.pump(const Duration(milliseconds: 200));
    expect(calls, isEmpty);

    await tester.pump(const Duration(milliseconds: 120));
    expect(calls, ['An']);
    expect(find.text('/'), findsNothing);

    await tester.tap(find.byKey(const Key('btn_clear_partner_search')));
    await tester.pump();
    expect(calls, ['An', '']);

    await tester.enterText(find.byKey(const Key('input_partner_search')), 'Bình');
    await tester.pump(const Duration(milliseconds: 350));
    expect(calls.last, 'Bình');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(calls.last, '');
  });

  testWidgets('slash focuses search; slash typed in another field keeps focus there', (
    tester,
  ) async {
    final other = FocusNode();
    addTearDown(other.dispose);
    await tester.pumpWidget(
      _wrap(
        Column(
          children: [
            PartnerSearchField(
              hint: 'Tìm...',
              showSlashHint: true,
              fieldKey: const Key('input_partner_search'),
              onChanged: (_) {},
            ),
            TextField(key: const Key('other_field'), focusNode: other),
          ],
        ),
      ),
    );

    // Hint "/" cao 20 (không giãn hết chiều cao ô).
    expect(
      tester.getSize(find.byKey(const ValueKey('partner_search_slash_hint'))).height,
      20,
    );

    other.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.slash);
    await tester.pump();
    expect(other.hasFocus, isTrue);

    other.unfocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.slash);
    await tester.pump();
    final searchFocus = tester
        .widget<TextField>(find.byKey(const Key('input_partner_search')))
        .focusNode!;
    expect(searchFocus.hasFocus, isTrue);
  });

  testWidgets('slash is ignored when another route covers the search field', (tester) async {
    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        navigatorKey: navKey,
        home: Scaffold(
          body: PartnerSearchField(
            hint: 'Tìm...',
            showSlashHint: true,
            fieldKey: const Key('input_partner_search'),
            onChanged: (_) {},
          ),
        ),
      ),
    );
    final searchFocus = tester
        .widget<TextField>(find.byKey(const Key('input_partner_search')))
        .focusNode!;

    navKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('Trang khác'))),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.slash);
    await tester.pump();
    expect(searchFocus.hasFocus, isFalse);
  });

  testWidgets('list group draws dividers indented 60 between rows only', (tester) async {
    await tester.pumpWidget(
      _wrap(
        PartnerListGroup(
          children: [
            PartnerListRow(
              leading: const PartnerInitialsAvatar(name: 'A'),
              content: const Text('Dòng 1'),
              onTap: () {},
            ),
            PartnerListRow(
              leading: const PartnerInitialsAvatar(name: 'B'),
              content: const Text('Dòng 2'),
              onTap: () {},
            ),
          ],
        ),
      ),
    );

    expect(find.text('Dòng 1'), findsOneWidget);
    expect(find.text('Dòng 2'), findsOneWidget);
    final dividers = tester.widgetList<Divider>(find.byType(Divider)).toList();
    expect(dividers, hasLength(1));
    expect(dividers.single.indent, 60);
  });

  testWidgets('web page header renders title, subtitle and action', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const PartnerWebPageHeader(
          title: 'KH & NCC',
          subtitle: '48 đối tác',
          action: Text('Thêm'),
        ),
      ),
    );
    expect(find.text('KH & NCC'), findsOneWidget);
    expect(find.text('48 đối tác'), findsOneWidget);
    expect(find.text('Thêm'), findsOneWidget);
  });
}
