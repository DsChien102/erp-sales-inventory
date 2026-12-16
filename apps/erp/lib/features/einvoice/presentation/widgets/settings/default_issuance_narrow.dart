import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../logic/default_issuance_configuration_copy.dart';
import '../../../logic/default_issuance_configuration_state.dart';
import '../../../logic/einvoice_configuration_display.dart';
import '../../../logic/einvoice_settings_view.dart';
import '../../support/einvoice_datetime_copy.dart';
import '../settings_info_row.dart';
import 'einvoice_template_select.dart';
import 'settings_info_group.dart';

/// Thân HD-04 iPhone — PA2 "Ô chọn trong nhóm" (`t8.css:359-367`, Q17).
class DefaultIssuanceNarrow extends StatelessWidget {
  const DefaultIssuanceNarrow({
    super.key,
    required this.state,
    required this.onSelectTemplate,
  });

  final DefaultIssuanceConfigurationLoaded state;
  final ValueChanged<String?> onSelectTemplate;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final selected = state.selectedTemplate;

    if (state.templates.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16), // t8.css:282
        children: [
          const VBanner(
            status: VBannerStatus.warning,
            title: DefaultIssuanceConfigurationCopy.noTemplatesTitle,
            description: DefaultIssuanceConfigurationCopy.noTemplatesDescription,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0), // t8.css:367
            child: Text(
              DefaultIssuanceConfigurationCopy.introText,
              style: VTypography.caption.copyWith(
                fontSize: 12, // t8.css:367
                height: 18 / 12,
                fontWeight: FontWeight.w500,
                color: colors.textSecondary,
              ),
            ),
          ),
        ],
      );
    }

    final selectCard = Container(
      padding: const EdgeInsets.all(16), // t8.css:362
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(12), // t8.css:361
      ),
      // Đang lưu: chỉ khối trường mờ 0.4 (`.t8-field.is-disabled`, t8.css:289),
      // nền thẻ vẫn trắng.
      child: Opacity(
        opacity: state.isSubmitting ? 0.4 : 1,
        child: VField(
          invalid: state.templateError != null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const VFieldLabel(
                DefaultIssuanceConfigurationCopy.templateLabel,
                isRequired: true,
              ),
              EInvoiceTemplateSelect(
                key: const Key('wgt_e01_u02_fr04_01'),
                templates: state.templates,
                selectedTemplateId: state.selectedTemplateId,
                invalid: state.templateError != null,
                enabled: !state.isSubmitting,
                onChanged: onSelectTemplate,
              ),
              if (state.templateError != null)
                VFieldError(state.templateError!)
              else if (state.lastSyncedAt != null)
                VFieldDescription(
                  EInvoiceDateTimeCopy.syncedAt(state.lastSyncedAt!),
                ),
            ],
          ),
        ),
      ),
    );

    return ListView(
      padding: const EdgeInsets.all(16), // t8.css:282
      children: [
        selectCard,
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0), // t8.css:367
          child: Text(
            DefaultIssuanceConfigurationCopy.introText,
            style: VTypography.caption.copyWith(
              fontSize: 12, // t8.css:367
              height: 18 / 12,
              fontWeight: FontWeight.w500,
              color: colors.textSecondary,
            ),
          ),
        ),
        if (selected != null) ...[
          const SettingsSectionLabel(
            DefaultIssuanceConfigurationCopy.templateInfoTitle,
            padding: EdgeInsets.fromLTRB(4, 24, 4, 8), // t8.css:360
          ),
          SettingsInfoGroup(
            children: [
              SettingsInfoRow(
                label: DefaultIssuanceConfigurationCopy.symbolLabel,
                value: templateSymbol(selected),
                labelSize: 14, // t8.css:365
                minHeight: 48, // t8.css:364
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              const SettingsInfoRow(
                label: DefaultIssuanceConfigurationCopy.authorityLabel,
                value: EInvoiceConfigurationDisplay.authorityWithTaxCode,
                labelSize: 14, // t8.css:365
                minHeight: 48, // t8.css:364
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              SettingsInfoRow(
                label: DefaultIssuanceConfigurationCopy.invoiceTypeLabel,
                value: selected.name,
                labelSize: 14, // t8.css:365
                minHeight: 48, // t8.css:364
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
