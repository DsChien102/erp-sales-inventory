import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/presentation/widgets/form/partner_duplicate_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const matches = [
    PartnerDuplicateMatchDto(
      partnerId: 'p-dup-1',
      displayName: 'Nguyễn Văn Trùng',
      matchedField: PartnerDuplicateMatchField.phone,
      matchLevel: PartnerDuplicateMatchLevel.possible,
      partnerType: PartnerType.person,
      matchedValue: '0901234567',
    ),
    PartnerDuplicateMatchDto(
      partnerId: 'p-dup-2',
      displayName: 'Công ty Trùng Hai',
      matchedField: PartnerDuplicateMatchField.email,
      matchLevel: PartnerDuplicateMatchLevel.possible,
      partnerType: PartnerType.organization,
      matchedValue: 'dup@example.com',
    ),
  ];

  const mine = PartnerDuplicateInput(
    isPerson: true,
    name: 'Nguyễn Văn Hùng',
    phone: '0901234567',
    email: 'dup@example.com',
  );

  testWidgets('390: tapping the second match opens its id', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    String? openedId;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showPartnerDuplicate(
                context: context,
                level: PartnerDuplicateMatchLevel.possible,
                matches: matches,
                mine: mine,
                onBack: () {},
                onOpen: (id) => openedId = id,
                onContinue: () {},
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Công ty Trùng Hai'));
    await tester.pumpAndSettle();
    expect(openedId, 'p-dup-2');
  });

  testWidgets(
    '1280: duplicate dialog marks the hit field and lists both records',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showPartnerDuplicate(
                  context: context,
                  level: PartnerDuplicateMatchLevel.possible,
                  matches: matches,
                  mine: mine,
                  onBack: () {},
                  onOpen: (_) {},
                  onContinue: () {},
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('Bạn đang nhập'), findsOneWidget);
      expect(find.text('Hồ sơ đã có (2)'), findsOneWidget);
      expect(find.text('Trùng'), findsWidgets);
      expect(find.text('Nguyễn Văn Trùng'), findsOneWidget);
      expect(find.text('Công ty Trùng Hai'), findsOneWidget);
    },
  );

  testWidgets('1280: exact duplicate offers Quay lại and Đi đến hồ sơ only', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showPartnerDuplicate(
                context: context,
                level: PartnerDuplicateMatchLevel.exact,
                matches: [matches.first],
                mine: mine,
                onBack: () {},
                onOpen: (_) {},
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Quay lại'), findsOneWidget);
    expect(find.text('Đi đến hồ sơ'), findsOneWidget);
    expect(find.text('Tiếp tục tạo mới'), findsNothing);
    expect(find.text('Xem chi tiết'), findsNothing);
  });
}
