import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/logic/partner_rules.dart';
import 'package:erp/features/partner/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  PartnerDetailDto personActive({
    List<PartnerAvailableAction> actions = const [
      PartnerAvailableAction.transform,
      PartnerAvailableAction.deactivate,
      PartnerAvailableAction.delete,
    ],
  }) {
    return PartnerDetailDto(
      partnerId: 'p-1',
      partnerType: PartnerType.person,
      status: PartnerStatus.active,
      displayName: 'Nguyễn Văn An',
      roles: const [PartnerRoleType.customer],
      availableActions: actions,
      expectedVersion: 1,
      personProfile: const PersonProfileDto(
        fullName: 'Nguyễn Văn An',
        phone: '0901234567',
      ),
    );
  }

  testWidgets('390: actions sheet has a close button, no Hủy, delete in its own block; keeps action_* keys', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: PartnerActionsSheet(dto: personActive()),
        ),
      ),
    );

    expect(find.byKey(const Key('wgt_e02_u01_fr01_01')), findsOneWidget);
    expect(find.text('Thao tác hồ sơ'), findsOneWidget);
    expect(find.byTooltip('Đóng'), findsOneWidget);
    expect(find.text('Hủy'), findsNothing);
    expect(find.byKey(const Key('action_transform')), findsOneWidget);
    expect(find.byKey(const Key('action_toggle_status')), findsOneWidget);
    expect(find.byKey(const Key('action_delete')), findsOneWidget);

    final toggleBox = find.ancestor(
      of: find.byKey(const Key('action_toggle_status')),
      matching: find.byType(Container),
    );
    final deleteBox = find.ancestor(
      of: find.byKey(const Key('action_delete')),
      matching: find.byType(Container),
    );
    expect(toggleBox.first, isNot(equals(deleteBox.first)));
  });

  testWidgets('delete action pops PartnerDetailAction.delete', (tester) async {
    PartnerDetailAction? selected;
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                selected = await showPartnerActionsSheet(context, personActive());
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('action_delete')));
    await tester.pumpAndSettle();
    expect(selected, PartnerDetailAction.delete);
  });

  testWidgets('hides transform for organization and shows reactivate when inactive', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: const Scaffold(
          body: PartnerActionsSheet(
            dto: PartnerDetailDto(
              partnerId: 'p-org',
              partnerType: PartnerType.organization,
              status: PartnerStatus.inactive,
              displayName: 'Công ty ABC',
              roles: [PartnerRoleType.customer],
              availableActions: [
                PartnerAvailableAction.reactivate,
                PartnerAvailableAction.delete,
              ],
              expectedVersion: 1,
            ),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('action_transform')), findsNothing);
    expect(find.text('Kích hoạt lại'), findsOneWidget);
    expect(find.byKey(const Key('action_delete')), findsOneWidget);
  });
}
