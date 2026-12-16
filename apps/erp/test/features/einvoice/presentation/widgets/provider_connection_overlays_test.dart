import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/presentation/widgets/settings/einvoice_confirm.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'wgt_e01_u01_fr08_01: O01 shows centered disconnect confirmation copy',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => VButton(
                label: 'Open',
                onPressed: () => showDisconnectProviderConfirm(
                  context,
                  ProviderConnectionStatus.connected,
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Ngắt kết nối MISA?'), findsOneWidget);
      expect(
        find.text(
          'Sau khi ngắt kết nối, không thể phát hành hóa đơn điện tử mới. Hóa đơn và lịch sử đã phát sinh vẫn được giữ nguyên.',
        ),
        findsOneWidget,
      );
      expect(find.text('Giữ kết nối'), findsOneWidget);
      expect(find.text('Ngắt kết nối'), findsOneWidget);
    },
  );
}
