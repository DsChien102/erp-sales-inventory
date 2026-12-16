import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../data/models.dart';
import '../../../logic/default_issuance_configuration_copy.dart';
import '../../../logic/einvoice_settings_view.dart';

/// Ô chọn mẫu hóa đơn riêng cho HD-04 iPhone (`t8.css:324-328, 388-393`, Q17).
/// Dùng `MenuAnchor` vì `VSelect` cố định chiều cao dòng 44 và không tách được
/// nhãn ô (chỉ ký hiệu) với dòng menu (ký hiệu + loại hóa đơn + ✓).
class EInvoiceTemplateSelect extends StatefulWidget {
  const EInvoiceTemplateSelect({
    super.key,
    required this.templates,
    required this.selectedTemplateId,
    required this.onChanged,
    this.invalid = false,
    this.enabled = true,
  });

  final List<ProviderTemplateDto> templates;
  final String? selectedTemplateId;
  final ValueChanged<String?> onChanged;
  final bool invalid;
  final bool enabled;

  @override
  State<EInvoiceTemplateSelect> createState() => _EInvoiceTemplateSelectState();
}

class _EInvoiceTemplateSelectState extends State<EInvoiceTemplateSelect> {
  final _menuController = MenuController();
  bool _isOpen = false;

  ProviderTemplateDto? get _selected {
    final id = widget.selectedTemplateId;
    if (id == null) return null;
    for (final t in widget.templates) {
      if (t.templateId == id) return t;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final selected = _selected;
    final borderColor = widget.invalid
        ? colors.danger
        : _isOpen
            ? colors.primary
            : widget.enabled
                ? colors.borderInput
                : colors.borderDefault; // t8.css:291 `.t8-select:disabled`

    return LayoutBuilder(
      builder: (context, constraints) {
        final menuWidth = constraints.maxWidth.isFinite ? constraints.maxWidth : 280.0;
        return MenuAnchor(
          controller: _menuController,
          alignmentOffset: const Offset(0, 4), // t8.css:326
          onOpen: () => setState(() => _isOpen = true),
          onClose: () => setState(() => _isOpen = false),
          style: MenuStyle(
            minimumSize: WidgetStatePropertyAll(Size(menuWidth, 0)),
            maximumSize: WidgetStatePropertyAll(Size(menuWidth, 360)),
            padding: const WidgetStatePropertyAll(EdgeInsets.all(8)), // t8.css:326
            backgroundColor: WidgetStatePropertyAll(colors.surface),
            elevation: const WidgetStatePropertyAll(2),
            shadowColor: const WidgetStatePropertyAll(Color(0x1F0E1116)),
            side: WidgetStatePropertyAll(BorderSide(color: colors.borderInput)),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(VRadius.input),
              ),
            ),
          ),
          menuChildren: [
            for (final template in widget.templates)
              SizedBox(
                width: menuWidth - 16, // t8.css:326 padding 8*2
                child: _TemplateOptionItem(
                  key: Key('template_option_${template.templateId}'),
                  template: template,
                  selected: template.templateId == widget.selectedTemplateId,
                  onTap: () {
                    _menuController.close();
                    widget.onChanged(template.templateId);
                  },
                ),
              ),
          ],
          builder: (context, controller, child) {
            return Semantics(
              button: true,
              label: DefaultIssuanceConfigurationCopy.templateLabel,
              child: InkWell(
                borderRadius: BorderRadius.circular(VRadius.input),
                onTap: !widget.enabled
                    ? null
                    : () {
                        if (controller.isOpen) {
                          controller.close();
                        } else {
                          controller.open();
                        }
                      },
                child: Container(
                  height: 44, // t8.css:90
                  padding: const EdgeInsets.only(left: 16), // t8.css:90
                  decoration: BoxDecoration(
                    color: colors.surface,
                    border: Border.all(color: borderColor),
                    borderRadius: BorderRadius.circular(VRadius.input),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          selected != null
                              ? templateOptionLabel(selected)
                              : DefaultIssuanceConfigurationCopy.templateHint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.bodyDefault.copyWith(
                            fontSize: 14, // t8.css:90
                            height: 22 / 14,
                            fontWeight: FontWeight.w500,
                            color: selected != null
                                ? colors.textPrimary
                                : colors.textMuted,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 40, // t8.css:93
                        height: 40,
                        child: Center(
                          child: VIcon(
                            icon: VIcons.chevronDown,
                            size: 20, // t8.css:93
                            color: _isOpen ? colors.textBrand : colors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _TemplateOptionItem extends StatefulWidget {
  const _TemplateOptionItem({
    super.key,
    required this.template,
    required this.selected,
    required this.onTap,
  });

  final ProviderTemplateDto template;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_TemplateOptionItem> createState() => _TemplateOptionItemState();
}

class _TemplateOptionItemState extends State<_TemplateOptionItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final titleColor = widget.selected ? colors.primary : colors.textPrimary;

    return Semantics(
      selected: widget.selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: _hovered ? colors.surfaceAlt : Colors.transparent,
        borderRadius: BorderRadius.circular(4), // t8.css:327
        child: InkWell(
          borderRadius: BorderRadius.circular(4),
          onHover: (v) => setState(() => _hovered = v),
          onTap: widget.onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52), // t8.css:388
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), // t8.css:388
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          templateOptionLabel(widget.template),
                          style: VTypography.bodyDefault.copyWith(
                            fontSize: 14, // t8.css:327
                            height: 22 / 14,
                            fontWeight: FontWeight.w600, // t8.css:390
                            color: titleColor,
                          ),
                        ),
                        Text(
                          widget.template.name,
                          style: VTypography.caption.copyWith(
                            fontSize: 12, // t8.css:391
                            height: 18 / 12,
                            fontWeight: FontWeight.w500,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.selected) ...[
                    const SizedBox(width: 8), // t8.css:388
                    VIcon(
                      icon: VIcons.check,
                      size: 18, // t8.css:393
                      color: colors.primary,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
