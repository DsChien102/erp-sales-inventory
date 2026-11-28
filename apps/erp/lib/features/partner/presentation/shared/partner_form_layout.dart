import 'dart:math' as math;

import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

enum PartnerFormTagKind { required, optional }

/// Nhóm thẻ form khổ iPhone (`.mfm-grp` / `.mfm-gh` / `.mfm-card`).
class PartnerFormGroup extends StatelessWidget {
  const PartnerFormGroup({
    super.key,
    required this.title,
    this.tag,
    required this.child,
  });

  final String title;
  final PartnerFormTagKind? tag;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, VSpacing.space2),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 15, // form-mobile.css:18
                    height: 22 / 15,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              if (tag != null) ...[
                const SizedBox(width: VSpacing.space2),
                _NarrowTag(kind: tag!),
              ],
            ],
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(VRadius.card),
            border: Border.all(color: colors.borderStrong),
          ),
          child: Padding(
            padding: const EdgeInsets.all(VSpacing.space4),
            child: child,
          ),
        ),
      ],
    );
  }
}

class _NarrowTag extends StatelessWidget {
  const _NarrowTag({required this.kind});

  final PartnerFormTagKind kind;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isReq = kind == PartnerFormTagKind.required;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: VSpacing.space2),
      decoration: BoxDecoration(
        color: isReq ? colors.surfaceBrand : VColors.neutral150,
        borderRadius: BorderRadius.circular(VRadius.pill),
      ),
      child: Text(
        isReq ? 'Bắt buộc' : 'Tùy chọn',
        style: VTypography.caption.copyWith(
          fontSize: 12,
          height: 18 / 12,
          fontWeight: FontWeight.w600,
          color: isReq ? colors.textBrand : colors.textSecondary,
        ),
      ),
    );
  }
}

/// Dòng thu gọn ở cuối form iPhone (`.mfm-more`) cho mục tuỳ chọn chưa nhập.
class PartnerFormCollapsedRow extends StatelessWidget {
  const PartnerFormCollapsedRow({
    super.key,
    required this.title,
    this.subtitle = 'Tùy chọn',
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VRadius.card),
        side: BorderSide(color: colors.borderStrong),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(
            horizontal: VSpacing.space4,
            vertical: VSpacing.space2,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 15,
                        height: 22 / 15,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: VTypography.bodySmall.copyWith(
                        height: 18 / 13,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              VIcon(
                icon: VIcons.chevronDown,
                size: 20,
                color: colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Thẻ mục form khổ web (`.wfm-card`): số tròn, tiêu đề 16 w700, nhãn Bắt buộc / Tùy chọn hoặc trailing.
class PartnerWideCard extends StatelessWidget {
  const PartnerWideCard({
    super.key,
    this.number,
    required this.title,
    this.tag,
    this.description,
    this.trailing,
    this.child,
  });

  final int? number;
  final String title;
  final PartnerFormTagKind? tag;
  final String? description;
  final Widget? trailing;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasBody = child != null;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderStrong),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          VSpacing.space6,
          VSpacing.space5,
          VSpacing.space6,
          hasBody ? VSpacing.space6 : VSpacing.space5,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (number != null) ...[
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: colors.borderDefault, // form-web.css:15 surface-subtle
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$number',
                      style: VTypography.caption.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 16,
                      height: 24 / 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.1,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                ?trailing,
                if (trailing == null && tag != null) _WideTag(kind: tag!),
              ],
            ),
            if (description != null) ...[
              const SizedBox(height: VSpacing.space2),
              Text(
                description!,
                style: VTypography.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
            if (hasBody) ...[
              const SizedBox(height: VSpacing.space4),
              child!,
            ],
          ],
        ),
      ),
    );
  }
}

class _WideTag extends StatelessWidget {
  const _WideTag({required this.kind});

  final PartnerFormTagKind kind;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isReq = kind == PartnerFormTagKind.required;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: VSpacing.space2),
      decoration: BoxDecoration(
        color: isReq ? colors.dangerBg : colors.borderDefault,
        borderRadius: BorderRadius.circular(VRadius.pill),
      ),
      child: Text(
        isReq ? 'Bắt buộc' : 'Tùy chọn',
        style: VTypography.caption.copyWith(
          fontSize: 12,
          height: 22 / 12,
          fontWeight: FontWeight.w600,
          color: isReq ? colors.danger : colors.textSecondary,
        ),
      ),
    );
  }
}

/// Khung web 2 cột: cột chính giãn (tối đa 1100 cùng cột phải 300 dính đỉnh khung nhìn).
class PartnerFormWideLayout extends StatelessWidget {
  const PartnerFormWideLayout({
    super.key,
    required this.main,
    required this.side,
    this.controller,
  });

  final List<Widget> main;
  final Widget side;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Khối 1100 canh giữa trong vùng đã trừ đệm ngang space8 hai bên ⇒
        // mép phải của khối cách mép phải vùng nhìn (maxWidth − 1100) / 2.
        final rightInset = math.max(
          VSpacing.space8,
          (constraints.maxWidth - 1100) / 2,
        );
        final maxSideHeight = math.max(120.0, constraints.maxHeight - 48);

        return Stack(
          children: [
            SingleChildScrollView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(
                VSpacing.space8,
                VSpacing.space6,
                VSpacing.space8,
                VSpacing.space8,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < main.length; i++) ...[
                              if (i > 0) const SizedBox(height: VSpacing.space4),
                              main[i],
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: VSpacing.space6),
                      const SizedBox(width: 300),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: VSpacing.space6,
              right: rightInset,
              width: 300,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxSideHeight),
                child: SingleChildScrollView(child: side),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Lưới 2 cột cho ô nhập trên web; tự về 1 cột khi bề ngang thẻ < 640 (Q15).
class PartnerFieldGrid extends StatelessWidget {
  const PartnerFieldGrid({
    super.key,
    required this.children,
    this.wide = const {},
  });

  final List<Widget> children;
  final Set<int> wide;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 640) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(height: VSpacing.space4),
                children[i],
              ],
            ],
          );
        }

        final rows = <Widget>[];
        var i = 0;
        while (i < children.length) {
          if (wide.contains(i)) {
            rows.add(children[i]);
            i++;
          } else if (i + 1 < children.length && !wide.contains(i + 1)) {
            rows.add(
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: children[i]),
                  const SizedBox(width: VSpacing.space5), // form-web.css:22
                  Expanded(child: children[i + 1]),
                ],
              ),
            );
            i += 2;
          } else {
            rows.add(
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: children[i]),
                  const SizedBox(width: VSpacing.space5),
                  const Expanded(child: SizedBox.shrink()),
                ],
              ),
            );
            i++;
          }
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var r = 0; r < rows.length; r++) ...[
              if (r > 0) const SizedBox(height: VSpacing.space4),
              rows[r],
            ],
          ],
        );
      },
    );
  }
}
