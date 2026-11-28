import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/widgets/profile_block/profile_block.dart';
import 'package:erp/core/widgets/profile_block/profile_block_tag.dart';
import 'package:erp/core/widgets/profile_block/profile_key_value.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );
  }

  testWidgets('profile block wide has icon title inside the card; narrow title outside', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const Column(
          children: [
            ProfileBlock(
              layout: ProfileBlockLayout.wide,
              title: 'Khối rộng',
              icon: VIcons.accountBalanceWallet,
              first: true,
              child: Text('Nội dung rộng'),
            ),
            ProfileBlock(
              layout: ProfileBlockLayout.narrow,
              title: 'Khối hẹp',
              icon: VIcons.accountBalanceWallet,
              child: Text('Nội dung hẹp'),
            ),
          ],
        ),
      ),
    );

    expect(find.text('Khối rộng'), findsOneWidget);
    expect(find.text('Khối hẹp'), findsOneWidget);
    expect(find.byType(VIcon), findsOneWidget);

    final wideCard = find.ancestor(
      of: find.text('Nội dung rộng'),
      matching: find.byType(Container),
    );
    expect(
      find.descendant(of: wideCard.first, matching: find.text('Khối rộng')),
      findsOneWidget,
    );

    final narrowTitleY = tester.getTopLeft(find.text('Khối hẹp')).dy;
    final narrowBodyY = tester.getTopLeft(find.text('Nội dung hẹp')).dy;
    expect(narrowTitleY, lessThan(narrowBodyY));
  });

  testWidgets('profile block adds the inter-block gap on top unless first', (tester) async {
    await tester.pumpWidget(
      wrap(
        const Column(
          children: [
            ProfileBlock(
              layout: ProfileBlockLayout.wide,
              title: 'Đầu',
              first: true,
              child: Text('A'),
            ),
            ProfileBlock(
              layout: ProfileBlockLayout.wide,
              title: 'Sau',
              child: Text('B'),
            ),
          ],
        ),
      ),
    );

    final firstTop = tester.getTopLeft(
      find.byWidgetPredicate((w) => w is ProfileBlock && w.first),
    ).dy;
    expect(firstTop, 0);

    final blocks = find.byType(ProfileBlock);
    final firstBottom = tester.getBottomLeft(blocks.at(0)).dy;
    final secondTop = tester.getTopLeft(blocks.at(1)).dy;
    expect(secondTop, firstBottom);
    final secondTitleTop = tester.getTopLeft(find.text('Sau')).dy;
    expect(secondTitleTop - firstBottom, greaterThan(0));
  });

  testWidgets('key value list hides empty rows when asked and shows — otherwise', (tester) async {
    const rows = [
      ProfileKeyValueRow('Họ tên', 'Nguyễn Văn A'),
      ProfileKeyValueRow('Ghi chú', null),
      ProfileKeyValueRow('SĐT', ''),
    ];

    await tester.pumpWidget(
      wrap(
        const Column(
          children: [
            ProfileKeyValueList(
              rows: rows,
              layout: ProfileBlockLayout.narrow,
              hideEmpty: true,
            ),
            ProfileKeyValueList(
              rows: rows,
              layout: ProfileBlockLayout.wide,
              hideEmpty: false,
            ),
          ],
        ),
      ),
    );

    expect(find.text('Họ tên'), findsNWidgets(2));
    expect(find.text('Ghi chú'), findsOneWidget);
    expect(find.text('SĐT'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(2));
  });

  testWidgets('block tag renders the four tones', (tester) async {
    await tester.pumpWidget(
      wrap(
        const Row(
          children: [
            ProfileBlockTag(label: 'S', tone: ProfileBlockTone.success),
            ProfileBlockTag(label: 'W', tone: ProfileBlockTone.warning),
            ProfileBlockTag(label: 'D', tone: ProfileBlockTone.danger),
            ProfileBlockTag(label: 'I', tone: ProfileBlockTone.info),
          ],
        ),
      ),
    );

    expect(find.text('S'), findsOneWidget);
    expect(find.text('W'), findsOneWidget);
    expect(find.text('D'), findsOneWidget);
    expect(find.text('I'), findsOneWidget);
  });
}
