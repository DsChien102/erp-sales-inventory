import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/partner/logic/partner_error_messages.dart';
import 'package:erp/features/partner/presentation.dart';

import 'contacts/partner_contact_form_args.dart';
import 'contacts/partner_contact_select_dialog.dart';

/// Opens SG-04 add-contact entry from partner detail and reloads on success.
Future<void> runPartnerDetailAddContactFlow({
  required BuildContext context,
  required String partnerId,
  required PartnerRepository repository,
  required Future<void> Function() onReload,
  List<String> excludePersonPartnerIds = const [],
  String? organizationName,
  AddContactMethod? method,
  ScaffoldMessengerState? messenger,
  GlobalKey? areaKey,
}) async {
  final chosen = method ?? await showPartnerContactAddMethodSheet(context);
  if (!context.mounted || chosen == null) return;

  switch (chosen) {
    case AddContactMethod.createNew:
      final result = await context.push<Object?>(
        '/partner/$partnerId/contacts/new',
        extra: PartnerContactFormArgs(organizationName: organizationName),
      );
      if (!context.mounted) return;
      await onReload();
      if (!context.mounted) return;
      if (result == true) {
        showPartnerToast(
          context,
          title: 'Thành công',
          message: 'Thêm người liên hệ thành công',
          type: VToastType.success,
          messenger: messenger,
          areaKey: areaKey,
        );
      }
    case AddContactMethod.selectExisting:
      final ids = await showPartnerContactSelect(
        context,
        organizationId: partnerId,
        repository: repository,
        organizationName: organizationName,
        excludePersonPartnerIds: excludePersonPartnerIds,
      );
      if (!context.mounted || ids == null || ids.isEmpty) return;

      try {
        for (final personPartnerId in ids) {
          await repository.addContact(
            organizationPartnerId: partnerId,
            personPartnerId: personPartnerId,
          );
        }
      } on Object catch (e) {
        if (!context.mounted) return;
        // Một phần có thể đã thêm: tải lại để màn khớp server.
        await onReload();
        if (!context.mounted) return;
        showPartnerToast(
          context,
          title: 'Không thành công',
          message: partnerErrorMessage(
            e,
            fallback: 'Không thể thêm người liên hệ. Vui lòng thử lại.',
            noPermission: 'Bạn không có quyền quản lý người liên hệ.',
          ),
          type: VToastType.danger,
          messenger: messenger,
          areaKey: areaKey,
        );
        return;
      }

      if (!context.mounted) return;
      await onReload();
      if (!context.mounted) return;
      showPartnerToast(
        context,
        title: 'Thành công',
        message: 'Thêm người liên hệ thành công',
        type: VToastType.success,
        messenger: messenger,
        areaKey: areaKey,
      );
  }
}
