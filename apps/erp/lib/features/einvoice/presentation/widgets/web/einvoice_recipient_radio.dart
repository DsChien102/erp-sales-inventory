import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../logic/order_einvoice_view.dart';

/// Shared recipient radio group + email input for HD-11 / HD-12 on both layouts (Q15, Q16).
class EInvoiceRecipientRadio extends StatelessWidget {
  const EInvoiceRecipientRadio({
    super.key,
    required this.wide,
    required this.suggestion,
    required this.pickOther,
    required this.controller,
    required this.locked,
    required this.showInvalidError,
    this.focusNode,
    this.onPickSuggested,
    this.onPickOther,
    this.onEmailChanged,
  });

  final bool wide;
  final RecipientSuggestion? suggestion;
  final bool pickOther;
  final TextEditingController controller;
  final bool locked;
  final bool showInvalidError;
  final FocusNode? focusNode;
  final VoidCallback? onPickSuggested;
  final VoidCallback? onPickOther;
  final ValueChanged<String>? onEmailChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasSuggestion = suggestion != null;
    final effectivePickOther = !hasSuggestion || pickOther;

    final helperText = showInvalidError
        ? 'Email không đúng định dạng.'
        : 'Chỉ áp dụng cho lần gửi này.';
    final helperStyle = VTypography.caption.copyWith(
      fontSize: wide ? 13 : 12,
      height: (wide ? 20 : 16) / (wide ? 13 : 12),
      fontWeight: FontWeight.w400, // einvoice.css:90 / t5.css:2297
      color: showInvalidError ? colors.danger : colors.textSecondary,
    );

    if (!wide) {
      return _buildNarrow(
        context,
        colors: colors,
        hasSuggestion: hasSuggestion,
        effectivePickOther: effectivePickOther,
        helperText: helperText,
        helperStyle: helperStyle,
      );
    }
    return _buildWide(
      context,
      colors: colors,
      hasSuggestion: hasSuggestion,
      effectivePickOther: effectivePickOther,
      helperText: helperText,
      helperStyle: helperStyle,
    );
  }

  Widget _buildNarrow(
    BuildContext context, {
    required VColorScheme colors,
    required bool hasSuggestion,
    required bool effectivePickOther,
    required String helperText,
    required TextStyle helperStyle,
  }) {
    if (!hasSuggestion) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 16, 2, 6), // t5.css:2279
            child: Text.rich(
              TextSpan(
                style: VTypography.caption.copyWith(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w600, // t5.css:2279
                  color: colors.textSecondary,
                ),
                children: [
                  const TextSpan(text: 'Email người nhận '),
                  TextSpan(
                    text: '*',
                    style: TextStyle(color: colors.danger),
                  ),
                ],
              ),
            ),
          ),
          _NarrowEmailInput(
            controller: controller,
            focusNode: focusNode,
            locked: locked,
            showInvalidError: showInvalidError,
            onChanged: onEmailChanged,
          ),
          const SizedBox(height: 6), // t5.css:2292
          Padding(
            padding: const EdgeInsets.only(left: 2), // t5.css:2297
            child: Text(helperText, style: helperStyle),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 16, 2, 6), // t5.css:2279
          child: Text(
            'Gửi đến',
            style: VTypography.caption.copyWith(
              fontSize: 12,
              height: 16 / 12,
              fontWeight: FontWeight.w600, // t5.css:2279
              color: colors.textSecondary,
            ),
          ),
        ),
        Opacity(
          opacity: locked ? 0.5 : 1, // t5.css:2283
          child: DecoratedBox(
            position: DecorationPosition.foreground, // viền vẽ trên các hàng Material
            decoration: BoxDecoration(
              border: Border.all(color: colors.borderDefault),
              borderRadius: BorderRadius.circular(VRadius.card),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(VRadius.card),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _NarrowRadioRow(
                    key: const Key('radio_recipient_suggested'),
                    selected: !effectivePickOther,
                    enabled: !locked,
                    title: suggestion!.email,
                    subtitle: 'Email của khách · ${suggestion!.sourceLabel}',
                    subtitleKey: const Key('label_suggestion_source'),
                    onTap: onPickSuggested,
                  ),
                  Divider(height: 1, thickness: 1, color: colors.borderDefault),
                  _NarrowRadioRow(
                    key: const Key('radio_recipient_other'),
                    selected: effectivePickOther,
                    enabled: !locked,
                    title: 'Gửi đến email khác',
                    subtitle: 'Nhập email nhận cho lần gửi này',
                    onTap: onPickOther,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (effectivePickOther) ...[
          const SizedBox(height: 8), // t5.css:2301
          _NarrowEmailInput(
            controller: controller,
            focusNode: focusNode,
            locked: locked,
            showInvalidError: showInvalidError,
            onChanged: onEmailChanged,
          ),
          const SizedBox(height: 6), // t5.css:2292
          Padding(
            padding: const EdgeInsets.only(left: 2), // t5.css:2297
            child: Text(helperText, style: helperStyle),
          ),
        ],
      ],
    );
  }

  Widget _buildWide(
    BuildContext context, {
    required VColorScheme colors,
    required bool hasSuggestion,
    required bool effectivePickOther,
    required String helperText,
    required TextStyle helperStyle,
  }) {
    final capStyle = VTypography.bodyDefault.copyWith(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w600, // einvoice.css:92
      color: colors.textPrimary,
    );

    if (!hasSuggestion) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Gửi đến', style: capStyle),
          const SizedBox(height: 10), // einvoice.css:92 (-4 on 14 gap)
          DecoratedBox(
            position: DecorationPosition.foreground, // viền vẽ trên các hàng Material
            decoration: BoxDecoration(
              border: Border.all(color: colors.borderDefault),
              borderRadius: BorderRadius.circular(VRadius.card),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(VRadius.card),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    color: colors.surfaceBrand,
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 4), // einvoice.css:98
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          TextSpan(
                            style: VTypography.bodyDefault.copyWith(
                              fontSize: 14,
                              height: 22 / 14,
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                            children: [
                              const TextSpan(text: 'Email người nhận '),
                              TextSpan(
                                text: '*',
                                style: TextStyle(color: colors.danger),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Khách chưa có email trong hồ sơ',
                          style: VTypography.bodySmall.copyWith(
                            fontSize: 13,
                            height: 20 / 13,
                            fontWeight: FontWeight.w400, // einvoice.css:101
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    color: colors.surfaceBrand,
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14), // einvoice.css:105
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _WideEmailInput(
                          controller: controller,
                          focusNode: focusNode,
                          locked: locked,
                          showInvalidError: showInvalidError,
                          onChanged: onEmailChanged,
                        ),
                        const SizedBox(height: 6), // einvoice.css:90
                        Text(helperText, style: helperStyle),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Gửi đến', style: capStyle),
        const SizedBox(height: 10), // einvoice.css:92 (-4 on 14 gap)
        Opacity(
          opacity: locked ? VOpacity.disabled : 1, // einvoice.css:94
          child: DecoratedBox(
            position: DecorationPosition.foreground, // viền vẽ trên các hàng Material
            decoration: BoxDecoration(
              border: Border.all(color: colors.borderDefault),
              borderRadius: BorderRadius.circular(VRadius.card),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(VRadius.card),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _WideRadioRow(
                    key: const Key('radio_recipient_suggested'),
                    selected: !effectivePickOther,
                    enabled: !locked,
                    title: suggestion!.email,
                    subtitle: 'Email của khách · ${suggestion!.sourceLabel}',
                    subtitleKey: const Key('label_suggestion_source'),
                    onTap: onPickSuggested,
                  ),
                  Divider(height: 1, thickness: 1, color: colors.borderDefault),
                  _WideRadioRow(
                    key: const Key('radio_recipient_other'),
                    selected: effectivePickOther,
                    enabled: !locked,
                    title: 'Gửi đến email khác',
                    subtitle: 'Nhập email nhận cho lần gửi này',
                    onTap: onPickOther,
                  ),
                  if (effectivePickOther)
                    Container(
                      color: colors.surfaceBrand,
                      padding: const EdgeInsets.fromLTRB(44, 0, 14, 14), // einvoice.css:104
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _WideEmailInput(
                            controller: controller,
                            focusNode: focusNode,
                            locked: locked,
                            showInvalidError: showInvalidError,
                            onChanged: onEmailChanged,
                          ),
                          const SizedBox(height: 6), // einvoice.css:90
                          Text(helperText, style: helperStyle),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NarrowRadioRow extends StatelessWidget {
  const _NarrowRadioRow({
    super.key,
    required this.selected,
    required this.enabled,
    required this.title,
    required this.subtitle,
    this.subtitleKey,
    this.onTap,
  });

  final bool selected;
  final bool enabled;
  final String title;
  final String subtitle;
  final Key? subtitleKey;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: enabled,
      button: true,
      child: Material(
        color: selected ? colors.surfaceBrand : colors.surface, // t5.css:2286
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56), // t5.css:2284
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ), // t5.css:2284
              child: Row(
                children: [
                  Container(
                    width: 20, // t5.css:2287
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.surface,
                      border: Border.all(
                        width: selected ? 6 : 2, // t5.css:2287-2288
                        color: selected ? colors.primary : colors.borderInput,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12), // t5.css:2284
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.bodyDefault.copyWith(
                            fontSize: 15,
                            height: 20 / 15,
                            fontWeight: FontWeight.w600, // t5.css:2290
                            color: colors.textPrimary,
                          ),
                        ),
                        Text(
                          subtitle,
                          key: subtitleKey,
                          style: VTypography.caption.copyWith(
                            fontSize: 12,
                            height: 16 / 12,
                            fontWeight: FontWeight.w400, // t5.css:2291
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WideRadioRow extends StatelessWidget {
  const _WideRadioRow({
    super.key,
    required this.selected,
    required this.enabled,
    required this.title,
    required this.subtitle,
    this.subtitleKey,
    this.onTap,
  });

  final bool selected;
  final bool enabled;
  final String title;
  final String subtitle;
  final Key? subtitleKey;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: enabled,
      button: true,
      child: Material(
        color: selected ? colors.surfaceBrand : colors.surface, // einvoice.css:97
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ), // einvoice.css:95
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start, // einvoice.css:95
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2), // einvoice.css:102
                  child: Container(
                    width: 18, // einvoice.css:102
                    height: 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? colors.primary : colors.surface,
                      border: Border.all(
                        width: selected ? 5 : 2, // einvoice.css:102-103
                        color: selected ? colors.primary : colors.borderInput,
                      ),
                    ),
                    child: selected
                        ? Center(
                            child: Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: colors.surface,
                              ),
                            ),
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 12), // einvoice.css:95
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 14,
                          height: 22 / 14,
                          fontWeight: FontWeight.w600, // einvoice.css:100
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2), // einvoice.css:99
                      Text(
                        subtitle,
                        key: subtitleKey,
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13,
                          height: 20 / 13,
                          fontWeight: FontWeight.w400, // einvoice.css:101
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NarrowEmailInput extends StatelessWidget {
  const _NarrowEmailInput({
    required this.controller,
    this.focusNode,
    required this.locked,
    required this.showInvalidError,
    this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool locked;
  final bool showInvalidError;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      height: 48, // t5.css:2293
      padding: const EdgeInsets.symmetric(horizontal: 14), // t5.css:2293
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(
          color: showInvalidError ? colors.danger : colors.borderInput,
        ), // t5.css:2293-2294
        borderRadius: BorderRadius.circular(VRadius.input),
      ),
      child: Row(
        children: [
          VIcon(icon: VIcons.mail, size: 18, color: colors.textSecondary), // t5.css:2295
          const SizedBox(width: 10), // t5.css:2293
          Expanded(
            child: TextField(
              key: const Key('field_recipient_email'),
              controller: controller,
              focusNode: focusNode,
              enabled: !locked,
              keyboardType: TextInputType.emailAddress,
              onChanged: onChanged,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 16, // t5.css:2296
                fontWeight: FontWeight.w400,
                color: colors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Nhập email',
                hintStyle: VTypography.bodyDefault.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: colors.textMuted,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                filled: false, // khung do Container vẽ; tắt viền / nền theme
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WideEmailInput extends StatelessWidget {
  const _WideEmailInput({
    required this.controller,
    this.focusNode,
    required this.locked,
    required this.showInvalidError,
    this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool locked;
  final bool showInvalidError;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      height: 40, // einvoice.css:89
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(
          color: showInvalidError ? colors.danger : colors.borderInput,
        ),
        borderRadius: BorderRadius.circular(VRadius.input),
      ),
      alignment: Alignment.center,
      child: TextField(
        key: const Key('field_recipient_email'),
        controller: controller,
        focusNode: focusNode,
        enabled: !locked,
        keyboardType: TextInputType.emailAddress,
        onChanged: onChanged,
        style: VTypography.bodyDefault.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: colors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: 'Nhập email',
          hintStyle: VTypography.bodyDefault.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: colors.textMuted,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          filled: false, // khung do Container vẽ; tắt viền / nền theme
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}
