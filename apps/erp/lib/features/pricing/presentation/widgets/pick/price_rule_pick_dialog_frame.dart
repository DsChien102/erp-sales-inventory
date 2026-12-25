import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/presentation/widgets/form/pricing_dialog_frame.dart';
import 'package:flutter/material.dart';

/// Định nghĩa cột cho bảng chọn web (T4-F4 `--pk-cols`, `t4.css:641`).
final class PriceRulePickColumn {
  const PriceRulePickColumn({
    this.label = '',
    this.width,
    this.flex = 1,
    this.numeric = false,
  });

  final String label;
  final double? width;
  final int flex;
  final bool numeric;
}

/// Khung hộp thoại 720 dạng bảng dùng chung 3 hộp chọn web (T4-F4 Q15, Q19).
class PriceRulePickDialogFrame extends StatelessWidget {
  const PriceRulePickDialogFrame({
    super.key,
    this.dialogKey,
    required this.title,
    this.subtitle,
    this.searchHint,
    this.searchController,
    this.onSearch,
    this.onClear,
    required this.columns,
    this.replaceTableWith,
    required this.tableBody,
  });

  final Key? dialogKey;
  final String title;
  final String? subtitle;
  final String? searchHint;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearch;
  final VoidCallback? onClear;
  final List<PriceRulePickColumn> columns;
  final Widget? replaceTableWith;
  final Widget tableBody;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final maxH = MediaQuery.sizeOf(context).height * 0.8; // t4.css:637

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 720, // t4.css:637
          maxHeight: maxH,
        ),
        child: PricingDialogFrame(
          key: dialogKey,
          title: title,
          subtitle: subtitle,
          onClose: () => Navigator.of(context).pop(null),
          scrollBody: false,
          bodyPadding: EdgeInsets.zero,
          body: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (searchHint != null && searchController != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ), // t4.css:639
                  child: SizedBox(
                    height: 40, // t4.css:640
                    child: VSearchBar(
                      key: const Key('input_price_rule_pick_search'),
                      controller: searchController,
                      hintText: searchHint!,
                      autofocus: true,
                      onChanged: onSearch,
                      onClear: onClear,
                    ),
                  ),
                )
              else
                const SizedBox(height: 8), // t4.css:641
              if (replaceTableWith != null)
                Flexible(child: replaceTableWith!)
              else ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 8,
                  ), // t4.css:642-643
                  decoration: BoxDecoration(
                    color: VColors.neutral50,
                    border: Border.symmetric(
                      horizontal: BorderSide(color: colors.borderDefault),
                    ),
                  ),
                  child: PriceRulePickGridRow(
                    columns: columns,
                    cells: [
                      for (final col in columns)
                        Text(
                          col.label,
                          textAlign: col.numeric ? TextAlign.right : null,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.caption.copyWith(
                            height: 18 / 12, // t4.css:643
                            fontWeight: FontWeight.w600,
                            color: colors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                Flexible(child: tableBody),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Hàng lưới theo danh sách cột [columns] (khe 14 px, `t4.css:642`).
class PriceRulePickGridRow extends StatelessWidget {
  const PriceRulePickGridRow({
    super.key,
    required this.columns,
    required this.cells,
  }) : assert(columns.length == cells.length);

  final List<PriceRulePickColumn> columns;
  final List<Widget> cells;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < columns.length; i++) ...[
          if (i > 0) const SizedBox(width: 14), // t4.css:642
          if (columns[i].width != null)
            SizedBox(width: columns[i].width, child: cells[i])
          else
            Expanded(flex: columns[i].flex, child: cells[i]),
        ],
      ],
    );
  }
}

/// Hàng dữ liệu bấm được trong bảng chọn web (`.t4pk-tr`, `t4.css:646-650`).
class PriceRulePickDialogRow extends StatelessWidget {
  const PriceRulePickDialogRow({
    super.key,
    required this.columns,
    required this.cells,
    required this.selected,
    required this.showBottomBorder,
    required this.label,
    required this.onTap,
  });

  final List<PriceRulePickColumn> columns;
  final List<Widget> cells;
  final bool selected;
  final bool showBottomBorder;
  final String label;

  /// `null` → hàng mờ, không bấm được (vd đơn vị chưa có khung giá, BR-05).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final row = Semantics(
      button: onTap != null,
      enabled: onTap != null,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? colors.surfaceBrand : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          hoverColor: VColors.neutral50,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52), // t4.css:646
            padding: const EdgeInsets.symmetric(horizontal: 24), // t4.css:642
            decoration: showBottomBorder
                ? BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: colors.borderDefault),
                    ),
                  )
                : null,
            child: PriceRulePickGridRow(columns: columns, cells: cells),
          ),
        ),
      ),
    );
    return onTap == null ? Opacity(opacity: 0.5, child: row) : row;
  }
}

/// Khung xương bảng chọn web (T4-F4 Q17, Q22).
class PriceRulePickDialogSkeleton extends StatelessWidget {
  const PriceRulePickDialogSkeleton({
    super.key,
    required this.columns,
    required this.rowCount,
    this.includeLeadingCircle = true,
  });

  final List<PriceRulePickColumn> columns;
  final int rowCount;
  final bool includeLeadingCircle;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return VSkeletonScope(
      child: ListView.builder(
        key: const Key('price_rule_pick_skeleton'),
        shrinkWrap: true,
        itemCount: rowCount,
        itemBuilder: (context, index) => Container(
          constraints: const BoxConstraints(minHeight: 52), // t4.css:646
          padding: const EdgeInsets.symmetric(horizontal: 24), // t4.css:642
          decoration: index < rowCount - 1
              ? BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: colors.borderDefault),
                  ),
                )
              : null,
          child: PriceRulePickGridRow(
            columns: columns,
            cells: [
              if (includeLeadingCircle)
                const VSkeleton.circle(size: 32)
              else
                const Align(
                  alignment: Alignment.centerLeft,
                  child: VSkeleton(width: 140, height: 14, borderRadius: 4),
                ),
              const Align(
                alignment: Alignment.centerLeft,
                child: VSkeleton(width: 160, height: 14, borderRadius: 4),
              ),
              const Align(
                alignment: Alignment.centerLeft,
                child: VSkeleton(width: 100, height: 12, borderRadius: 4),
              ),
              const Align(
                alignment: Alignment.centerLeft,
                child: VSkeleton(width: 70, height: 18, borderRadius: 9),
              ),
              const SizedBox.shrink(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Trạng thái rỗng / lỗi thay cho cả đầu bảng + thân (`.t4pk-center`, `t4.css:660`).
class PriceRulePickDialogCenterState extends StatelessWidget {
  const PriceRulePickDialogCenterState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.onRetry,
  });

  final VIcons icon;
  final String title;
  final String description;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 48), // t4.css:660
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      child: Center(
        child: VEmptyState(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              VEmptyHeader(
                children: [
                  VEmptyMedia(icon: icon),
                  VEmptyTitle(title),
                  VEmptyDescription(description),
                ],
              ),
              if (onRetry != null)
                VEmptyContent(
                  child: VButton(
                    key: const Key('btn_price_rule_pick_retry'),
                    label: 'Thử lại',
                    onPressed: onRetry,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
