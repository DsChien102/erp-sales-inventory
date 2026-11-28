import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/models/partner_enums.dart';
import '../../shared/partner_dialog.dart';

/// PT-03 "Thêm KH & NCC mới" — hộp thoại web 520 (`.wpc-*`).
class PartnerCreateTypeDialog extends StatefulWidget {
  const PartnerCreateTypeDialog({super.key});

  @override
  State<PartnerCreateTypeDialog> createState() => _PartnerCreateTypeDialogState();
}

class _PartnerCreateTypeDialogState extends State<PartnerCreateTypeDialog> {
  PartnerType _selected = PartnerType.person;

  /// Phím trong hộp: mũi tên đổi lựa chọn, Enter = "Tiếp tục".
  /// Chỉ khi focus đang ở chính hộp (mặc định khi mở) — Tab sang "Hủy" / "Đóng"
  /// thì Enter là bấm nút đó. Hộp đang đóng (không còn là route trên cùng) thì bỏ qua.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (ModalRoute.of(context)?.isCurrent != true) return KeyEventResult.ignored;
    if (!node.hasPrimaryFocus) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.arrowLeft) {
      _toggle();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter) {
      _confirm();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _toggle() {
    setState(() {
      _selected = _selected == PartnerType.person ? PartnerType.organization : PartnerType.person;
    });
  }

  void _confirm() {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    Navigator.of(context).pop(_selected);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 12, 0), // list-web.css:127
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Thêm KH & NCC mới',
                    style: VTypography.headingH3.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 26 / 18,
                      letterSpacing: -0.2,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                const PartnerDialogCloseButton(size: 40),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 20), // list-web.css:131
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _RadioCard(
                  key: const Key('partner_create_person'),
                  icon: VIcons.person,
                  title: 'Tạo cá nhân',
                  desc: 'Dành cho khách hàng hoặc cá nhân không có pháp nhân',
                  selected: _selected == PartnerType.person,
                  onTap: () => setState(() => _selected = PartnerType.person),
                ),
                const SizedBox(height: 10),
                _RadioCard(
                  key: const Key('partner_create_organization'),
                  icon: VIcons.apartment,
                  title: 'Tạo tổ chức',
                  desc: 'Dành cho công ty, cửa hàng, đại lý, đơn vị kinh doanh',
                  selected: _selected == PartnerType.organization,
                  onTap: () => setState(() => _selected = PartnerType.organization),
                ),
              ],
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.borderDefault)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: VSpacing.space6,
                vertical: VSpacing.space3,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  VButton(
                    label: 'Hủy',
                    variant: VButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).pop(null),
                  ),
                  const SizedBox(width: VSpacing.space2),
                  VButton(
                    label: 'Tiếp tục',
                    onPressed: _confirm,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RadioCard extends StatelessWidget {
  const _RadioCard({
    super.key,
    required this.icon,
    required this.title,
    required this.desc,
    required this.selected,
    required this.onTap,
  });

  final VIcons icon;
  final String title;
  final String desc;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      label: title,
      child: Material(
        color: selected ? colors.surfaceBrand : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VRadius.card),
          side: BorderSide(
            color: selected ? colors.primary : colors.borderStrong,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(VRadius.card),
          hoverColor: VColors.neutral50,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), // list-web.css:132
            child: Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.surface,
                    border: Border.all(
                      color: selected ? colors.primary : colors.borderInput,
                      width: selected ? 6 : 1,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: VTypography.bodyDefault.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        desc,
                        style: VTypography.bodySmall.copyWith(
                          height: 20 / 13,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? colors.surface : colors.surfaceBrand,
                    borderRadius: BorderRadius.circular(VRadius.iconBox),
                  ),
                  child: VIcon(icon: icon, size: 20, color: colors.primary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
