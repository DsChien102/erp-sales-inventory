import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/assistant/data.dart' hide TableRow;
import 'package:erp/features/assistant/data.dart' as data show TableRow;
import 'package:erp/features/assistant/presentation/assistant_open_target.dart';
import 'package:erp/features/assistant/presentation/widgets/assistant_result_list.dart';
import 'package:erp/features/assistant/presentation/widgets/assistant_result_table.dart';
import 'package:flutter/material.dart' hide TableRow;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/assistant_samples.dart';

void main() {
  Future<List<String>> pumpWithRouter(WidgetTester tester, Widget child, {required double width}) async {
    final pushed = <String>[];
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: child,
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/products/items/:id/view',
          builder: (_, s) {
            pushed.add(s.uri.path);
            return const Scaffold(body: Text('sp'));
          },
        ),
        GoRoute(
          path: '/orders/:id',
          builder: (_, s) {
            pushed.add(s.uri.path);
            return const Scaffold(body: Text('order'));
          },
        ),
        GoRoute(
          path: '/sales/orders/:id',
          builder: (_, s) {
            pushed.add(s.uri.path);
            return const Scaffold(body: Text('order-old'));
          },
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router));
    await tester.pumpAndSettle();
    return pushed;
  }

  testWidgets('390 forecastBlock: Nên nhập 5 lần, 78, ô null là —, không có VTable', (tester) async {
    await pumpWithRouter(tester, const AssistantResultList(block: forecastBlock), width: 390);
    expect(find.text('Nên nhập'), findsNWidgets(5));
    expect(find.text('78'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(find.byType(VTable), findsNothing);
  });

  testWidgets('390 stockBlock: 36,5 nổi bên phải; dòng Sữa đặc Ông Thọ không có chevronRight và không điều hướng', (tester) async {
    final pushed = await pumpWithRouter(tester, const AssistantResultList(block: stockBlock), width: 390);
    expect(find.text('36,5'), findsOneWidget);
    final chevrons = find.byWidgetPredicate((w) => w is VIcon && w.icon == VIcons.chevronRight);
    expect(chevrons, findsNWidgets(2));
    await tester.tap(find.text('Sữa đặc Ông Thọ lon 380g'));
    await tester.pumpAndSettle();
    expect(pushed, isEmpty);
    await tester.tap(find.text('Sữa tươi Vinamilk hộp 1L'));
    await tester.pumpAndSettle();
    expect(pushed, ['/products/items/p-01/view']);
  });

  testWidgets('390 top5Block: xếp hạng 1–5 và 18.720.000đ', (tester) async {
    await pumpWithRouter(tester, const AssistantResultList(block: top5Block), width: 390);
    for (var i = 1; i <= 5; i++) {
      expect(find.text('$i'), findsOneWidget);
    }
    expect(find.text('18.720.000đ'), findsOneWidget);
  });

  testWidgets('390 bảng số lượng bán có ĐVT: vẫn xếp hạng, đơn vị đứng sau số', (tester) async {
    const block = TableBlock(
      title: 'Số lượng bán theo sản phẩm',
      columns: [
        TableColumn(key: 'nhom', name: 'Sản phẩm', kind: ColumnKind.chu),
        TableColumn(key: 'dvt', name: 'ĐVT', kind: ColumnKind.chu),
        TableColumn(key: 'gia_tri', name: 'Số lượng bán', kind: ColumnKind.so),
      ],
      rows: [
        data.TableRow(cells: {'nhom': 'Thuốc tẩy giun', 'dvt': 'viên', 'gia_tri': 1040}),
        data.TableRow(cells: {'nhom': 'Hàng cũ', 'dvt': null, 'gia_tri': 5}),
      ],
    );
    await pumpWithRouter(tester, const AssistantResultList(block: block), width: 390);
    expect(find.text('1.040 viên'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('ĐVT'), findsNothing);
  });

  testWidgets('1280 ordersBlock: đầu cột Mã đơn không viết hoa; bấm 4.250.000đ mở đơn o-131; 3 chevronRight', (tester) async {
    final pushed = await pumpWithRouter(tester, const AssistantResultTable(block: ordersBlock), width: 1280);
    expect(find.text('Mã đơn'), findsOneWidget);
    expect(find.text('MÃ ĐƠN'), findsNothing);
    expect(find.byWidgetPredicate((w) => w is VIcon && w.icon == VIcons.chevronRight), findsNWidgets(3));
    await tester.tap(find.text('4.250.000đ'));
    await tester.pumpAndSettle();
    expect(pushed, [assistantOpenLocation(ordersBlock.rows.first.open!)]);
  });

  testWidgets('1280 stockBlock: dòng thứ ba không có TableRowInkWell', (tester) async {
    await pumpWithRouter(tester, const AssistantResultTable(block: stockBlock), width: 1280);
    expect(find.byType(TableRowInkWell), findsNWidgets((stockBlock.columns.length + 1) * 2));
    final thirdRowCell = find.text('Sữa đặc Ông Thọ lon 380g');
    expect(find.ancestor(of: thirdRowCell, matching: find.byType(TableRowInkWell)), findsNothing);
  });

  testWidgets('1024 với 7 cột và tên khách 240 ký tự không tràn', (tester) async {
    final wideBlock = TableBlock(
      title: 'Khách nợ',
      columns: const [
        TableColumn(key: 'khach', name: 'Khách hàng', kind: ColumnKind.chu),
        TableColumn(key: 'ma', name: 'Mã', kind: ColumnKind.chu),
        TableColumn(key: 'nhom', name: 'Nhóm khách hàng dài', kind: ColumnKind.chu),
        TableColumn(key: 'sl', name: 'Số đơn', kind: ColumnKind.so),
        TableColumn(key: 'no', name: 'Còn nợ', kind: ColumnKind.tien),
        TableColumn(key: 'tl', name: 'Tỷ lệ', kind: ColumnKind.phanTram),
        TableColumn(key: 'ngay', name: 'Gần nhất', kind: ColumnKind.ngay),
      ],
      rows: [
        data.TableRow(
          cells: {
            'khach': 'Công ty TNHH Thực phẩm và Thương mại An Phát ' * 6,
            'ma': 'KH-000123',
            'nhom': 'Đại lý cấp 1 miền Nam',
            'sl': 14,
            'no': 123456789,
            'tl': 45.6,
            'ngay': '2026-11-22T09:12:00+07:00',
          },
          open: const OpenTarget(loai: 'khach_hang', id: 'c1'),
        ),
      ],
    );
    await pumpWithRouter(tester, AssistantResultTable(block: wideBlock), width: 1024);
    expect(tester.takeException(), isNull);
  });

  testWidgets('1280: cột chữ thứ hai quá dài thì xuống dòng, không bị cắt', (tester) async {
    final long = 'Đại lý cấp một khu vực miền Nam ' * 5;
    final block = TableBlock(
      title: 'Khách hàng',
      columns: const [
        TableColumn(key: 'khach', name: 'Khách hàng', kind: ColumnKind.chu),
        TableColumn(key: 'nhom', name: 'Nhóm', kind: ColumnKind.chu),
      ],
      rows: [
        data.TableRow(cells: {'khach': 'An Phát', 'nhom': long}),
      ],
    );
    await pumpWithRouter(tester, AssistantResultTable(block: block), width: 1280);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.textContaining('Đại lý cấp một')).height, greaterThan(22));
  });

  testWidgets('320 với tên 120 ký tự không tràn', (tester) async {
    final narrowBlock = TableBlock(
      title: 'Tồn kho',
      columns: const [
        TableColumn(key: 'ten', name: 'Sản phẩm', kind: ColumnKind.chu),
        TableColumn(key: 'ton', name: 'Tồn', kind: ColumnKind.so),
        TableColumn(key: 'tien', name: 'Giá trị', kind: ColumnKind.tien),
      ],
      rows: [
        data.TableRow(
          cells: {
            'ten': 'Sản phẩm rất dài ' * 8,
            'ton': 123,
            'tien': 987654321,
          },
          open: const OpenTarget(loai: 'san_pham', id: 'p1'),
        ),
      ],
    );
    await pumpWithRouter(tester, AssistantResultList(block: narrowBlock), width: 320);
    expect(tester.takeException(), isNull);
  });
}
