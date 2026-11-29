import 'package:erp/core/config/wide_layout.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:flutter/material.dart';

import 'partner_transform_blocking_banner.dart';
import 'transform/partner_transform_narrow.dart';
import 'transform/partner_transform_wide.dart';

class PartnerTransformPreviewView extends StatelessWidget {
  const PartnerTransformPreviewView({
    super.key,
    required this.partner,
    required this.organization,
    required this.onBack,
    required this.onContinue,
    this.errorMessage,
    this.isSubmitting = false,
  });

  final PartnerDetailDto partner;
  final OrganizationProfileInput organization;
  final VoidCallback onBack;
  final VoidCallback onContinue;
  final String? errorMessage;
  final bool isSubmitting;

  @override
  Widget build(BuildContext context) {
    final person = partner.personProfile;
    assert(person != null, 'Transform preview requires a person profile');
    final error = errorMessage?.trim();
    final banner = error != null && error.isNotEmpty
        ? PartnerTransformBlockingBanner(message: error)
        : null;
    final roleLabel = _roleLabel(partner.roles);

    if (isWideLayout(context)) {
      return PartnerTransformPreviewWide(
        person: person!,
        organization: organization,
        roleLabel: roleLabel,
        blockingBanner: banner,
        isSubmitting: isSubmitting,
        onBack: onBack,
        onContinue: onContinue,
      );
    }

    return PartnerTransformPreviewNarrow(
      person: person!,
      organization: organization,
      roleLabel: roleLabel,
      blockingBanner: banner,
      isSubmitting: isSubmitting,
      onBack: onBack,
      onContinue: onContinue,
    );
  }

  String _roleLabel(List<PartnerRoleType> roles) {
    final isCustomer = roles.contains(PartnerRoleType.customer);
    final isSupplier = roles.contains(PartnerRoleType.supplier);
    if (isCustomer && isSupplier) return 'KH & NCC';
    if (isSupplier) return 'Nhà cung cấp';
    return 'Khách hàng';
  }
}
