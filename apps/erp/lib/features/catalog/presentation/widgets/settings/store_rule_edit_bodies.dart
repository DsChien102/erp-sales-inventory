import 'package:erp/core/config/wide_layout.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../logic/product_settings_view.dart';
import '../../utils/catalog_currency_formatters.dart';
import '../dashed_border_container.dart';
import '../pcc/product_form_dialog.dart';
import '../product_form_bottom_bar.dart';

/// Thân hộp thoại SP-19 Chỉnh sửa khung giá trên web (Q25).
class StoreRuleEditWebBody extends StatelessWidget {
  const StoreRuleEditWebBody({
    super.key,
    required this.listController,
    required this.floorController,
    required this.basePriceController,
    required this.listError,
    required this.floorError,
    required this.listMarkupPct,
    required this.floorMarkupPct,
    required this.basePriceExample,
    required this.onStepList,
    required this.onStepFloor,
    required this.onChanged,
    required this.saveEnabled,
    required this.isSaving,
    required this.onCancel,
    required this.onSave,
  });

  final TextEditingController listController;
  final TextEditingController floorController;
  final TextEditingController basePriceController;
  final String? listError;
  final String? floorError;
  final double? listMarkupPct;
  final double? floorMarkupPct;
  final double? basePriceExample;
  final ValueChanged<double> onStepList;
  final ValueChanged<double> onStepFloor;
  final VoidCallback onChanged;
  final bool saveEnabled;
  final bool isSaving;
  final VoidCallback? onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    final listPreview = (basePriceExample != null && listMarkupPct != null)
        ? formatCatalogCurrency(
            storeRuleExample(basePriceExample!, listMarkupPct! / 100),
          )
        : '—';
    final floorPreview = (basePriceExample != null && floorMarkupPct != null)
        ? formatCatalogCurrency(
            storeRuleExample(basePriceExample!, floorMarkupPct! / 100),
          )
        : '—';

    return ProductFormDialog(
      title: 'Chỉnh sửa khung giá',
      groups: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: VIcon(
                    icon: VIcons.info,
                    size: 16,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      style: VTypography.bodySmall.copyWith(
                        height: 20 / 13,
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                      ),
                      children: [
                        const TextSpan(
                          text: 'Tỷ lệ dưới đây sẽ được áp dụng cho mọi đơn vị chọn ',
                        ),
                        TextSpan(
                          text: '"Theo khung giá cửa hàng"',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _PercentStepField(
                    label: 'Giá niêm yết (tỷ lệ lãi)',
                    inputKey: const Key('input_list_markup'),
                    incKey: const Key('btn_list_markup_inc'),
                    decKey: const Key('btn_list_markup_dec'),
                    controller: listController,
                    errorText: listError,
                    helperText: 'Tính theo % trên Giá cơ sở',
                    onStep: onStepList,
                    onChanged: onChanged,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _PercentStepField(
                    label: 'Giá sàn (tỷ lệ sàn)',
                    inputKey: const Key('input_floor_markup'),
                    incKey: const Key('btn_floor_markup_inc'),
                    decKey: const Key('btn_floor_markup_dec'),
                    controller: floorController,
                    errorText: floorError,
                    helperText: null,
                    onStep: onStepFloor,
                    onChanged: onChanged,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            DashedBorderContainer(
              radius: VRadius.card,
              color: colors.borderStrong,
              dashWidth: 4,
              dashSpace: 3,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'XEM TRƯỚC VỚI VÍ DỤ',
                      style: VTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 260),
                      child: VField(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const VFieldLabel('Giá cơ sở (ví dụ)'),
                            const SizedBox(height: 6),
                            VMoneyField(
                              controller: basePriceController,
                              suffixText: 'đ',
                              onChanged: (_) => onChanged(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _previewLine(colors, 'Giá niêm yết (dự kiến)', listPreview),
                    const SizedBox(height: 8),
                    _previewLine(colors, 'Giá sàn (dự kiến)', floorPreview),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
      footer: ProductFormDialogFooter(
        onCancel: onCancel,
        onSave: onSave,
        saveEnabled: saveEnabled,
        isLoading: isSaving,
      ),
    );
  }

  Widget _previewLine(VColorScheme colors, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: VTypography.bodyDefault.copyWith(
            height: 22 / 14,
            fontWeight: FontWeight.w500,
            color: colors.textSecondary,
          ),
        ),
        Text(
          value,
          style: VTypography.bodyDefault.copyWith(
            height: 22 / 14,
            fontWeight: FontWeight.w700,
            color: colors.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _PercentStepField extends StatefulWidget {
  const _PercentStepField({
    required this.label,
    required this.inputKey,
    required this.incKey,
    required this.decKey,
    required this.controller,
    required this.errorText,
    required this.helperText,
    required this.onStep,
    required this.onChanged,
  });

  final String label;
  final Key inputKey;
  final Key incKey;
  final Key decKey;
  final TextEditingController controller;
  final String? errorText;
  final String? helperText;
  final ValueChanged<double> onStep;
  final VoidCallback onChanged;

  @override
  State<_PercentStepField> createState() => _PercentStepFieldState();
}

class _PercentStepFieldState extends State<_PercentStepField> {
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocus);
  }

  void _onFocus() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocus);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasError = widget.errorText != null;
    final focused = _focusNode.hasFocus;

    return VField(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          VFieldLabel(widget.label),
          const SizedBox(height: 6),
          Container(
            height: 48,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border.all(
                color: hasError ? colors.danger : (focused ? colors.primary : colors.borderInput),
              ),
              borderRadius: BorderRadius.circular(VRadius.input),
              boxShadow: focused && !hasError
                  ? [BoxShadow(color: colors.successBg, spreadRadius: 3)]
                  : null,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: TextField(
                      key: widget.inputKey,
                      focusNode: _focusNode,
                      controller: widget.controller,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                      ],
                      style: VTypography.headingH3.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (_) => widget.onChanged(),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 10, 0),
                  child: Text(
                    '%',
                    style: VTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w500,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                Container(
                  width: 32,
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(color: colors.borderDefault),
                    ),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: InkWell(
                          key: widget.incKey,
                          hoverColor: VColors.neutral150,
                          onTap: () => widget.onStep(0.1),
                          child: Center(
                            child: Semantics(
                              label: 'Tăng 0,1',
                              child: VIcon(
                                icon: VIcons.chevronUp,
                                size: 14,
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: colors.borderDefault,
                      ),
                      Expanded(
                        child: InkWell(
                          key: widget.decKey,
                          hoverColor: VColors.neutral150,
                          onTap: () => widget.onStep(-0.1),
                          child: Center(
                            child: Semantics(
                              label: 'Giảm 0,1',
                              child: VIcon(
                                icon: VIcons.chevronDown,
                                size: 14,
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (hasError) ...[
            const SizedBox(height: 6),
            Text(
              widget.errorText!,
              style: VTypography.caption.copyWith(
                height: 18 / 12,
                fontWeight: FontWeight.w500,
                color: colors.danger,
              ),
            ),
          ] else if (widget.helperText != null) ...[
            const SizedBox(height: 6),
            Text(
              widget.helperText!,
              style: VTypography.caption.copyWith(
                height: 18 / 12,
                fontWeight: FontWeight.w500,
                color: colors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Trang SP-19 Chỉnh sửa khung giá trên iPhone (Q26).
class StoreRuleEditMobileBody extends StatelessWidget {
  const StoreRuleEditMobileBody({
    super.key,
    required this.listController,
    required this.floorController,
    required this.basePriceController,
    required this.listError,
    required this.floorError,
    required this.listMarkupPct,
    required this.floorMarkupPct,
    required this.basePriceExample,
    required this.onStepList,
    required this.onStepFloor,
    required this.onChanged,
    required this.saveEnabled,
    required this.isSaving,
    required this.onCancel,
    required this.onSave,
  });

  final TextEditingController listController;
  final TextEditingController floorController;
  final TextEditingController basePriceController;
  final String? listError;
  final String? floorError;
  final double? listMarkupPct;
  final double? floorMarkupPct;
  final double? basePriceExample;
  final ValueChanged<double> onStepList;
  final ValueChanged<double> onStepFloor;
  final VoidCallback onChanged;
  final bool saveEnabled;
  final bool isSaving;
  final VoidCallback? onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    final listPreview = (basePriceExample != null && listMarkupPct != null)
        ? formatCatalogCurrency(
            storeRuleExample(basePriceExample!, listMarkupPct! / 100),
          )
        : '—';
    final floorPreview = (basePriceExample != null && floorMarkupPct != null)
        ? formatCatalogCurrency(
            storeRuleExample(basePriceExample!, floorMarkupPct! / 100),
          )
        : '—';

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: VPageScaffold(
        title: 'Chỉnh sửa khung giá',
        showBackButton: false,
        leading: hidesBackButton(context) ? null : IconButton(
          icon: VIcon(icon: VIcons.arrowBack, color: colors.textPrimary),
          onPressed: onCancel,
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text.rich(
                TextSpan(
                  style: VTypography.bodySmall.copyWith(
                    height: 20 / 13,
                    color: colors.textSecondary,
                  ),
                  children: [
                    const TextSpan(text: 'Áp dụng cho mọi đơn vị chọn '),
                    TextSpan(
                      text: '"Theo khung giá cửa hàng"',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const TextSpan(text: '. Tính theo % trên Giá cơ sở.'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.all(color: colors.borderDefault),
                borderRadius: BorderRadius.circular(VRadius.card),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _PercentStepperRow(
                    title: 'Giá niêm yết',
                    subtitle: 'Tỷ lệ lãi',
                    inputKey: const Key('input_list_markup'),
                    incKey: const Key('btn_list_markup_inc'),
                    decKey: const Key('btn_list_markup_dec'),
                    controller: listController,
                    errorText: listError,
                    onStep: onStepList,
                    onChanged: onChanged,
                  ),
                  Divider(height: 1, thickness: 1, color: colors.borderDefault),
                  _PercentStepperRow(
                    title: 'Giá sàn',
                    subtitle: 'Tỷ lệ sàn',
                    inputKey: const Key('input_floor_markup'),
                    incKey: const Key('btn_floor_markup_inc'),
                    decKey: const Key('btn_floor_markup_dec'),
                    controller: floorController,
                    errorText: floorError,
                    onStep: onStepFloor,
                    onChanged: onChanged,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
              child: Text(
                'Xem trước với ví dụ',
                style: VTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.textSecondary,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.all(color: colors.borderDefault),
                borderRadius: BorderRadius.circular(VRadius.card),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Giá cơ sở (ví dụ)',
                    style: VTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  VMoneyField(
                    controller: basePriceController,
                    suffixText: 'đ',
                    onChanged: (_) => onChanged(),
                  ),
                  const SizedBox(height: 12),
                  _previewRow(
                    colors,
                    'Giá niêm yết (dự kiến)',
                    listPreview,
                    colors.textBrand,
                  ),
                  const SizedBox(height: 8),
                  _previewRow(
                    colors,
                    'Giá sàn (dự kiến)',
                    floorPreview,
                    colors.textPrimary,
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomBar: ProductFormBottomBar(
          onCancel: onCancel,
          isLoading: isSaving,
          saveEnabled: saveEnabled,
          onSave: onSave,
        ),
      ),
    );
  }

  Widget _previewRow(
    VColorScheme colors,
    String label,
    String value,
    Color valueColor,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: VTypography.bodyDefault.copyWith(color: colors.textSecondary),
        ),
        Text(
          value,
          style: VTypography.bodyDefault.copyWith(
            fontWeight: FontWeight.w600,
            color: valueColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _PercentStepperRow extends StatefulWidget {
  const _PercentStepperRow({
    required this.title,
    required this.subtitle,
    required this.inputKey,
    required this.incKey,
    required this.decKey,
    required this.controller,
    required this.errorText,
    required this.onStep,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final Key inputKey;
  final Key incKey;
  final Key decKey;
  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<double> onStep;
  final VoidCallback onChanged;

  @override
  State<_PercentStepperRow> createState() => _PercentStepperRowState();
}

class _PercentStepperRowState extends State<_PercentStepperRow> {
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocus);
  }

  void _onFocus() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocus);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasError = widget.errorText != null;
    final focused = _focusNode.hasFocus;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          fontSize: 15, // t2.css:1510
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle,
                        style: VTypography.caption.copyWith(
                          height: 17 / 12,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _stepBtn(
                      key: widget.decKey,
                      icon: VIcons.minus,
                      onTap: () => widget.onStep(-0.1),
                      colors: colors,
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 82,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colors.surface,
                        border: Border.all(
                          color: hasError
                              ? colors.danger
                              : (focused ? colors.primary : colors.borderInput),
                        ),
                        borderRadius: BorderRadius.circular(VRadius.input),
                        boxShadow: focused && !hasError
                            ? [
                                BoxShadow(
                                  color: colors.successBg,
                                  spreadRadius: 3,
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 46,
                            child: TextField(
                              key: widget.inputKey,
                              focusNode: _focusNode,
                              controller: widget.controller,
                              textAlign: TextAlign.right,
                              keyboardType: const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[\d.,]'),
                                ),
                              ],
                              style: TextStyle(
                                fontSize: 17, // t2.css:1516
                                fontWeight: FontWeight.w700,
                                color: hasError ? colors.danger : colors.textPrimary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                              onChanged: (_) => widget.onChanged(),
                            ),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '%',
                            style: VTypography.bodyDefault.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    _stepBtn(
                      key: widget.incKey,
                      icon: VIcons.add,
                      onTap: () => widget.onStep(0.1),
                      colors: colors,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (hasError)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                widget.errorText!,
                style: VTypography.bodySmall.copyWith(
                  height: 20 / 13,
                  color: colors.danger,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _stepBtn({
    required Key key,
    required VIcons icon,
    required VoidCallback onTap,
    required VColorScheme colors,
  }) {
    return InkWell(
      key: key,
      borderRadius: BorderRadius.circular(VRadius.input),
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(color: colors.borderStrong),
          borderRadius: BorderRadius.circular(VRadius.input),
        ),
        alignment: Alignment.center,
        child: VIcon(icon: icon, size: 18, color: colors.textPrimary),
      ),
    );
  }
}
