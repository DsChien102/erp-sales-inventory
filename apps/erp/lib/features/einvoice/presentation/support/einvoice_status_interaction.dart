import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/einvoice/data/models.dart';

/// Shared interaction rule for E-Invoice surfaces that show a status badge.
///
/// Any control whose **active** status maps to [VComponentTone.primary]
/// (processing/sending) must be non-interactive (no onTap / click). Visual
/// badge treatment is unchanged — only interaction is gated.
abstract final class EInvoiceStatusInteraction {
  /// Whether a control presenting [tone] may accept taps.
  static bool allowsTap(VComponentTone tone) => tone != VComponentTone.primary;

  static VComponentTone forIssuance(IssuanceDisplayState state) => switch (state) {
    IssuanceDisplayState.notIssued => VComponentTone.neutral,
    IssuanceDisplayState.processing => VComponentTone.primary,
    IssuanceDisplayState.issued => VComponentTone.success,
    IssuanceDisplayState.failed => VComponentTone.danger,
  };

  static VComponentTone forDelivery(DeliveryDisplayState state) => switch (state) {
    DeliveryDisplayState.notSent => VComponentTone.neutral,
    DeliveryDisplayState.sending => VComponentTone.primary,
    DeliveryDisplayState.sent => VComponentTone.success,
    DeliveryDisplayState.failed => VComponentTone.danger,
    DeliveryDisplayState.unknown => VComponentTone.warning,
  };

  static bool allowsTapForIssuance(IssuanceDisplayState state) => allowsTap(forIssuance(state));

  static bool allowsTapForDelivery(DeliveryDisplayState state) => allowsTap(forDelivery(state));
}
