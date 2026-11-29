import 'package:erp/features/partner/data/models/partner_models.dart';

/// Blocked outcomes for transform flow (ready to map from command failures).
enum PartnerTransformBlockedKind {
  noPermission,
  staleData,
}

/// Maps application blocked codes used by transform command failures.
PartnerTransformBlockedKind? partnerTransformBlockedKindFromCode(String code) {
  return switch (code) {
    PartnerErrorCodes.noPermission => PartnerTransformBlockedKind.noPermission,
    PartnerErrorCodes.stateChanged => PartnerTransformBlockedKind.staleData,
    _ => null,
  };
}
