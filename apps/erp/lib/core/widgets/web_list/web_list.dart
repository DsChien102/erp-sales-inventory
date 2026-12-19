import 'dart:math' as math;

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/config/wide_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Đầu trang web dùng chung cho SG-01 / SG-08 (← `.t5w-head`, t5.css:808-816).
class WebListPageHead extends StatelessWidget {
  const WebListPageHead({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.backKey,
    this.action,
    this.dense = false,
    this.leftPadding,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Key? backKey;
  final Widget? action;
  final bool dense;
  final double? leftPadding;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final showBack = onBack != null && !hidesBackButton(context);
    // Ẩn mũi tên thì lùi tiêu đề vào thẳng mép thẻ (32).
    final left = onBack != null && !showBack
        ? math.max(leftPadding ?? 32, 32.0)
        : (leftPadding ?? 20);
    return Padding(
      padding: dense
          ? EdgeInsets.fromLTRB(left, 16, 32, 12) // t5.css:888
          : EdgeInsets.fromLTRB(left, 24, 32, 16), // t5.css:808
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showBack) ...[
            Align(
              alignment: dense ? Alignment.center : Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.only(top: dense ? 0 : 2), // t5.css:812
                child: Semantics(
                  button: true,
                  label: 'Quay lại',
                  child: Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      key: backKey,
                      customBorder: const CircleBorder(),
                      hoverColor: VColors.neutral150, // t5.css:813
                      onTap: onBack,
                      child: SizedBox(
                        width: 40, // t5.css:812
                        height: 40,
                        child: Center(
                          child: VIcon(
                            icon: VIcons.arrowBack,
                            size: 22, // t5.css:814
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: dense ? 8 : 12), // t5.css:888 / t5.css:808
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: dense
                        ? TextStyle(
                            fontSize: 24, // t5.css:889
                            height: 32 / 24,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                            color: colors.textPrimary,
                          )
                        : TextStyle(
                            fontSize: 28, // t5.css:810
                            height: 36 / 28,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                            color: colors.textPrimary,
                          ),
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodyDefault.copyWith(
                      height: 22 / 14, // t5.css:811
                      fontWeight: FontWeight.w500,
                      color: colors.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
              ],
            ),
          ),
          if (action != null) ...[
            const SizedBox(width: 12),
            action!,
          ],
        ],
      ),
    );
  }
}

/// Thẻ chứa tab + thanh công cụ + bảng + chân (← `.t5w-card`, t5.css:817).
class WebListCard extends StatelessWidget {
  const WebListCard({
    super.key,
    required this.children,
  });

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final radius = BorderRadius.circular(VRadius.card);
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 0, 32, 24), // t5.css:817
        child: DecoratedBox(
          // Viền vẽ đè lên trên để con có nền riêng không che mất.
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: colors.borderDefault),
          ),
          child: Material(
            color: colors.surface,
            borderRadius: radius,
            child: ClipRRect(
              borderRadius: radius,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class WebListTab {
  const WebListTab({this.key, required this.label, this.count});

  final Key? key;
  final String label;
  final int? count;
}

/// Thanh tab trong thẻ web (← `.t5w-tabs`, t5.css:818-824).
class WebListTabs extends StatelessWidget {
  const WebListTabs({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelected,
  });

  final List<WebListTab> tabs;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12), // t5.css:818
        child: Row(
          children: [
            for (var i = 0; i < tabs.length; i++) ...[
              if (i > 0) const SizedBox(width: 4), // t5.css:818
              _WebListTabItem(
                tab: tabs[i],
                isSelected: i == selected,
                onTap: () => onSelected(i),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _WebListTabItem extends StatefulWidget {
  const _WebListTabItem({
    required this.tab,
    required this.isSelected,
    required this.onTap,
  });

  final WebListTab tab;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<_WebListTabItem> createState() => _WebListTabItemState();
}

class _WebListTabItemState extends State<_WebListTabItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final fg = widget.isSelected
        ? colors.textBrand
        : (_hovered ? colors.textPrimary : colors.textSecondary);
    final pillBg = widget.isSelected ? colors.surfaceBrand : VColors.neutral150;
    final pillFg = widget.isSelected ? colors.textBrand : colors.textSecondary;

    return Semantics(
      selected: widget.isSelected,
      button: true,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          key: widget.tab.key,
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: SizedBox(
            height: 48, // t5.css:819
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12), // t5.css:819
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.tab.label,
                        style: VTypography.bodyDefault.copyWith(
                          fontWeight: FontWeight.w600,
                          color: fg,
                        ),
                      ),
                      if (widget.tab.count != null) ...[
                        const SizedBox(width: 8), // t5.css:819
                        Container(
                          constraints: const BoxConstraints(minWidth: 24), // t5.css:821
                          height: 20, // t5.css:821
                          padding: const EdgeInsets.symmetric(horizontal: 7), // t5.css:821
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: pillBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${widget.tab.count}',
                            style: VTypography.caption.copyWith(
                              height: 1.0,
                              fontWeight: FontWeight.w600,
                              color: pillFg,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (widget.isSelected)
                  Positioned(
                    left: 8, // t5.css:824
                    right: 8,
                    bottom: 0,
                    height: 2,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: BorderRadius.circular(2),
                      ),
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

/// Hàng công cụ dưới tab (← `.t5w-tools`, t5.css:825).
class WebListTools extends StatelessWidget {
  const WebListTools({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), // t5.css:825
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: child,
    );
  }
}

final class WebListCell {
  const WebListCell({
    required this.child,
    this.width,
    this.flexWidth,
    this.alignEnd = false,
  });

  final Widget child;
  final double? width;
  final double? flexWidth;
  final bool alignEnd;
}

Widget _buildCellsRow(List<WebListCell> cells) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      for (var i = 0; i < cells.length; i++) ...[
        if (i > 0) const SizedBox(width: 16), // t5.css:828
        Builder(
          builder: (_) {
            final cell = cells[i];
            final content = Align(
              alignment: cell.alignEnd ? Alignment.centerRight : Alignment.centerLeft,
              child: cell.child,
            );
            if (cell.width != null) {
              return SizedBox(width: cell.width, child: content);
            }
            if (cell.flexWidth != null) {
              return SizedBox(width: cell.flexWidth, child: content);
            }
            return Expanded(child: content);
          },
        ),
      ],
    ],
  );
}

/// Dòng tiêu đề cột bảng web (← `.t5w-tr--head`, t5.css:831-832).
class WebListTableHeadRow extends StatelessWidget {
  const WebListTableHeadRow({super.key, required this.cells});

  final List<WebListCell> cells;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 12, 8), // t5.css:828,831
      decoration: BoxDecoration(
        color: VColors.neutral50,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: DefaultTextStyle.merge(
        style: VTypography.caption.copyWith(
          height: 18 / 12, // t5.css:832
          fontWeight: FontWeight.w600,
          color: colors.textSecondary,
        ),
        child: _buildCellsRow(cells),
      ),
    );
  }
}

/// Dòng dữ liệu bảng web: hover / focus báo về `cells(hovered)`, Enter/Space mở dòng (← `.t5w-tr`).
class WebListTableRow extends StatefulWidget {
  const WebListTableRow({
    super.key,
    required this.cells,
    required this.onOpen,
    this.selected = false,
  });

  final List<WebListCell> Function(bool hovered) cells;
  final VoidCallback onOpen;
  final bool selected;

  @override
  State<WebListTableRow> createState() => _WebListTableRowState();
}

class _WebListTableRowState extends State<WebListTableRow> {
  bool _hovered = false;
  bool _focused = false;

  bool get _hot => _hovered || _focused || widget.selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: FocusableActionDetector(
        onFocusChange: (v) => setState(() => _focused = v),
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onOpen();
              return null;
            },
          ),
        },
        child: Material(
          color: _hot ? VColors.neutral50 : colors.surface, // t5.css:835
          child: InkWell(
            onTap: widget.onOpen,
            hoverColor: VColors.neutral50,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 12, 10), // t5.css:828
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: colors.borderDefault)),
              ),
              child: _buildCellsRow(widget.cells(_hot)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Chân bảng web (← `.t5w-foot`, t5.css:857-858).
class WebListTableFoot extends StatelessWidget {
  const WebListTableFoot({super.key, required this.text});

  final InlineSpan text;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10), // t5.css:857
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      child: Text.rich(
        text,
        style: VTypography.bodySmall.copyWith(
          height: 20 / 13, // t5.css:857
          fontWeight: FontWeight.w500,
          color: colors.textSecondary,
        ),
      ),
    );
  }
}

/// Khối canh giữa cho trạng thái rỗng / lỗi / không quyền trong thẻ web (← `.t5w-center`, t5.css:859).
class WebListCenter extends StatelessWidget {
  const WebListCenter({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32), // t5.css:859
          child: child,
        ),
      ),
    );
  }
}

/// Avatar tròn 32 nền successBg chữ primary (← `.t5w-av`, t5.css:838).
class WebListAvatar extends StatelessWidget {
  const WebListAvatar({super.key, required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return ExcludeSemantics(
      child: Container(
        width: 32, // t5.css:838
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.successBg,
          shape: BoxShape.circle,
        ),
        child: Text(
          initials,
          style: TextStyle(
            fontSize: 12, // t5.css:838
            fontWeight: FontWeight.w600,
            height: 1.0,
            color: colors.primary,
          ),
        ),
      ),
    );
  }
}

/// Khung trang web ≥ 1024: đầu trang nằm trên nền, thân chiếm phần còn lại (hết bề ngang).
class WebPageScaffold extends StatelessWidget {
  const WebPageScaffold({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.action,
  });

  final String title;
  final String? subtitle;
  final Widget? action;
  final Widget body;

  /// `true` khi cửa sổ đủ rộng để dùng khung này thay app bar.
  static bool appliesTo(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= VBreakpoints.desktop;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.vColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WebListPageHead(
              title: title,
              subtitle: subtitle,
              action: action,
              leftPadding: 32,
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}
