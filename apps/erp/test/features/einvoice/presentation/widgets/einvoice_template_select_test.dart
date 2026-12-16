import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/einvoice/presentation/widgets/settings/einvoice_template_select.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t8f1_samples.dart';

void main() {
  testWidgets('template menu rows show symbol type and check', (tester) async {
    String? selected = t8Templates[0].templateId;

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: EInvoiceTemplateSelect(
              key: const Key('wgt_e01_u02_fr04_01'),
              templates: t8Templates,
              selectedTemplateId: selected,
              onChanged: (v) => selected = v,
            ),
          ),
        ),
      ),
    );

    // field shows symbol only
    expect(find.text('1C26TAA'), findsOneWidget);
    expect(find.text('Hóa đơn giá trị gia tăng'), findsNothing);

    await tester.tap(find.byKey(const Key('wgt_e01_u02_fr04_01')));
    await tester.pumpAndSettle();

    expect(find.text('Hóa đơn giá trị gia tăng'), findsOneWidget);
    expect(find.text('Hóa đơn bán hàng'), findsOneWidget);
    expect(find.text('Hóa đơn giá trị gia tăng (máy tính tiền)'), findsOneWidget);
    expect(find.byType(VIcon), findsNWidgets(2)); // chevronDown + check on selected

    // menu selects and closes
    await tester.tap(find.byKey(Key('template_option_${t8Templates[2].templateId}')));
    await tester.pumpAndSettle();

    expect(selected, t8Templates[2].templateId);
    expect(find.text('Hóa đơn bán hàng'), findsNothing);
  });
}
