import 'package:flutter_test/flutter_test.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/presentation/support/einvoice_status_interaction.dart';

void main() {
  group('EInvoiceStatusInteraction', () {
    test('processing badge tone never allows tap', () {
      expect(
        EInvoiceStatusInteraction.allowsTap(VComponentTone.primary),
        isFalse,
      );
    });

    test('non-processing badge tones allow tap', () {
      expect(EInvoiceStatusInteraction.allowsTap(VComponentTone.neutral), isTrue);
      expect(EInvoiceStatusInteraction.allowsTap(VComponentTone.success), isTrue);
      expect(EInvoiceStatusInteraction.allowsTap(VComponentTone.danger), isTrue);
    });

    test('issuance processing maps to non-interactive', () {
      expect(
        EInvoiceStatusInteraction.allowsTapForIssuance(
          IssuanceDisplayState.processing,
        ),
        isFalse,
      );
      expect(
        EInvoiceStatusInteraction.allowsTapForIssuance(
          IssuanceDisplayState.notIssued,
        ),
        isTrue,
      );
    });

    test('delivery sending maps to non-interactive', () {
      expect(
        EInvoiceStatusInteraction.allowsTapForDelivery(
          DeliveryDisplayState.sending,
        ),
        isFalse,
      );
      expect(
        EInvoiceStatusInteraction.allowsTapForDelivery(
          DeliveryDisplayState.notSent,
        ),
        isTrue,
      );
      expect(
        EInvoiceStatusInteraction.allowsTapForDelivery(
          DeliveryDisplayState.unknown,
        ),
        isTrue,
      );
    });
  });
}
