import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_canvas_sheet.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_compact_segmented.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dialog_frame.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_icon_box.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_inset_group.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_more_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(body: child),
    );

void main() {
  testWidgets('compact_segmented_counts', (tester) async {
    String selected = 'todo';
    await tester.pumpWidget(
      _wrap(
        InventoryCompactSegmented<String>(
          items: const [
            ('todo', 'Cần làm', 2),
            ('done', 'Đã công bố', 3),
          ],
          selected: selected,
          onChanged: (v) => selected = v,
        ),
      ),
    );
    expect(find.text('Cần làm'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Đã công bố'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.text('Đã công bố'));
    expect(selected, 'done');
  });

  testWidgets('more_menu_label', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _wrap(
        Center(
          child: InventoryMoreMenu(
            label: 'Bỏ lần tính',
            tooltip: 'Thao tác khác: Bỏ lần tính',
            onSelected: () => tapped = true,
          ),
        ),
      ),
    );
    await tester.tap(find.byType(InventoryMoreMenu));
    await tester.pumpAndSettle();
    expect(find.text('Bỏ lần tính'), findsOneWidget);
    await tester.tap(find.text('Bỏ lần tính'));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
  });

  testWidgets('icon_box_tones', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const Row(
          children: [
            InventoryIconBox(icon: VIcons.calendar),
            InventoryIconBox(
              icon: VIcons.warning,
              tone: InventoryIconTone.warn,
            ),
            InventoryIconBox(
              icon: VIcons.error,
              tone: InventoryIconTone.danger,
            ),
          ],
        ),
      ),
    );
    expect(find.byType(InventoryIconBox), findsNWidgets(3));
  });

  testWidgets('dialog_frame_footer_start and close', (tester) async {
    var closed = false;
    await tester.pumpWidget(
      _wrap(
        Center(
          child: InventoryDialogFrame(
            title: 'Đã công bố giá vốn 11/2026',
            subtitle: 'Phụ đề',
            body: const Text('Thân hộp'),
            footer: const [Text('Trái'), Text('Phải')],
            footerStart: true,
            onClose: () => closed = true,
          ),
        ),
      ),
    );
    expect(find.text('Đã công bố giá vốn 11/2026'), findsOneWidget);
    expect(find.text('Phụ đề'), findsOneWidget);
    await tester.tap(find.byTooltip('Đóng'));
    expect(closed, isTrue);
  });

  testWidgets('inset_group_divider_indent', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const InventoryInsetGroup(
          dividerIndent: 48,
          rows: [
            Text('Dòng 1'),
            Text('Dòng 2'),
          ],
        ),
      ),
    );
    final div = tester.widget<Divider>(find.byType(Divider));
    expect(div.indent, 48);
  });

  testWidgets('canvas_sheet_footer_and_trailing', (tester) async {
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => TextButton(
            onPressed: () {
              showInventoryCanvasSheet<void>(
                context,
                title: 'Chi tiết tính',
                subtitle: '8 sản phẩm',
                subtitleTrailing: const Text('Khớp'),
                footer: const Text('Nút chân'),
                child: const Text('Nội dung'),
              );
            },
            child: const Text('Mở'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mở'));
    await tester.pumpAndSettle();
    expect(find.text('Khớp'), findsOneWidget);
    expect(find.text('Nút chân'), findsOneWidget);
  });
}
