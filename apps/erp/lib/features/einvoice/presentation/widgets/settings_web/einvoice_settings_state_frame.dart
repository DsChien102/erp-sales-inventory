import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Khung trang web dùng cho trạng thái chung (đang tải, lỗi tải, không quyền) — Q25.
/// Đầu không dòng phụ; thẻ trắng viền `borderStrong` bo 12 cao tối thiểu 520 (`overview-web.css:38-39`).
class EInvoiceSettingsStateFrame extends StatelessWidget {
  const EInvoiceSettingsStateFrame({
    super.key,
    required this.child,
    this.onCrumbTap,
  });

  final Widget child;
  final VoidCallback? onCrumbTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Scaffold(
      backgroundColor: colors.background, // overview-web.css:2
      body: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120), // overview-web.css:4
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 20, 32, 40), // overview-web.css:3
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _SettingsCrumbButton(
                      onTap: onCrumbTap ?? () => context.go('/more/settings'),
                    ),
                  ),
                  const SizedBox(height: 12), // 20 - 8 (overview-web.css:11)
                  Text(
                    'Hóa đơn điện tử',
                    style: VTypography.headingH2.copyWith(
                      fontSize: 22, // overview-web.css:12
                      height: 32 / 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 20), // overview-web.css:3
                  Container(
                    constraints: const BoxConstraints(minHeight: 520), // overview-web.css:38
                    decoration: BoxDecoration(
                      color: colors.surface,
                      border: Border.all(color: colors.borderStrong),
                      borderRadius: BorderRadius.circular(12), // overview-web.css:38
                    ),
                    alignment: Alignment.center,
                    child: child,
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

class _SettingsCrumbButton extends StatefulWidget {
  const _SettingsCrumbButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_SettingsCrumbButton> createState() => _SettingsCrumbButtonState();
}

class _SettingsCrumbButtonState extends State<_SettingsCrumbButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final fg = _hovered ? colors.textPrimary : colors.textSecondary;

    return Transform.translate(
      offset: const Offset(-6, 0), // overview-web.css:8
      child: Material(
        color: _hovered ? colors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(8), // overview-web.css:8
        child: InkWell(
          key: const Key('btn_einvoice_crumb'),
          borderRadius: BorderRadius.circular(8),
          onHover: (v) => setState(() => _hovered = v),
          onTap: widget.onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 32), // overview-web.css:8
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6), // overview-web.css:8
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  VIcon(
                    icon: VIcons.chevronLeft,
                    size: 16, // overview-web.css:10
                    color: fg,
                  ),
                  const SizedBox(width: 4), // overview-web.css:8
                  Text(
                    'Thiết lập',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13, // overview-web.css:8
                      height: 20 / 13,
                      fontWeight: FontWeight.w600,
                      color: fg,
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
