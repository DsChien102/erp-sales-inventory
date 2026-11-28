import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/core/widgets/profile_block/profile_block.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_repository.dart';
import 'package:flutter/material.dart';

class ReceiptHistorySection extends StatefulWidget {
  const ReceiptHistorySection({
    super.key,
    required this.supplierId,
    required this.repository,
    required this.onViewAll,
    required this.onOpenReceipt,
    this.layout = ProfileBlockLayout.narrow,
  });

  final String supplierId;
  final GoodsReceiptRepository repository;
  final VoidCallback onViewAll;
  final ValueChanged<String> onOpenReceipt;
  final ProfileBlockLayout layout;

  @override
  State<ReceiptHistorySection> createState() => _ReceiptHistorySectionState();
}

class _ReceiptHistorySectionState extends State<ReceiptHistorySection> {
  bool _loading = true;
  bool _hasError = false;
  List<ReceiptListRow> _rows = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _hasError = false;
      });
    }
    try {
      final list = await widget.repository.list(
        supplierId: widget.supplierId,
        limit: 5,
      );
      if (mounted) {
        setState(() {
          _rows = list;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _loading = false;
        });
      }
    }
  }

  String _formatMeta(ReceiptListRow row) {
    final counts = '${row.lineCount} dòng (${row.lotCount} lô)';
    final raw = row.businessDate.trim();
    if (raw.isEmpty) return counts;
    final parsed = DateTime.tryParse(raw);
    final dateText = parsed != null ? VDateTime.date(parsed) : raw;
    return '$dateText · $counts';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isNarrow = widget.layout == ProfileBlockLayout.narrow;

    if (_loading) {
      return ProfileBlock(
        layout: widget.layout,
        title: 'Lịch sử nhập hàng',
        icon: VIcons.download,
        child: isNarrow
            ? const Padding(
                padding: EdgeInsets.all(VSpacing.space4),
                child: Center(child: CircularProgressIndicator()),
              )
            : const Column(
                children: [
                  VSkeleton(height: 40, width: double.infinity),
                  SizedBox(height: VSpacing.space2),
                  VSkeleton(height: 40, width: double.infinity),
                ],
              ),
      );
    }

    if (_hasError) {
      return ProfileBlock(
        layout: widget.layout,
        title: 'Lịch sử nhập hàng',
        icon: VIcons.download,
        child: Padding(
          padding: EdgeInsets.all(isNarrow ? VSpacing.space4 : 0),
          child: Row(
            children: [
              Expanded(
                child: VText(
                  'Không tải được lịch sử nhập hàng.',
                  variant: VTextVariant.bodySmall,
                  color: colors.textSecondary,
                ),
              ),
              VButton(
                label: 'Thử lại',
                variant: VButtonVariant.tertiary,
                onPressed: _load,
              ),
            ],
          ),
        ),
      );
    }

    if (_rows.isEmpty) {
      if (isNarrow) {
        return Padding(
          padding: const EdgeInsets.only(top: VSpacing.space4),
          child: VText(
            'Chưa có lịch sử nhập hàng từ nhà cung cấp này.',
            variant: VTextVariant.bodySmall,
            color: colors.textSecondary,
          ),
        );
      }
      return ProfileBlock(
        layout: ProfileBlockLayout.wide,
        title: 'Lịch sử nhập hàng',
        icon: VIcons.download,
        child: VText(
          'Chưa có lịch sử nhập hàng từ nhà cung cấp này.',
          variant: VTextVariant.bodySmall,
          color: colors.textSecondary,
        ),
      );
    }

    return ProfileBlock(
      layout: widget.layout,
      title: 'Lịch sử nhập hàng',
      icon: VIcons.download,
      trailing: ProfileBlockLink(label: 'Xem tất cả', onTap: widget.onViewAll),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < _rows.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: colors.borderDefault),
            InkWell(
              onTap: () => widget.onOpenReceipt(_rows[i].receiptId),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isNarrow ? VSpacing.space4 : 0,
                  vertical: isNarrow ? 12 : 10,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _rows[i].receiptNo,
                            style: VTypography.bodyDefaultMono.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatMeta(_rows[i]),
                            style: VTypography.bodySmall.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: VSpacing.space2),
                    Text(
                      '${MoneyFormatter.formatMinorPlain(_rows[i].landedTotalVnd)} ₫',
                      style: VTypography.bodyDefaultMono.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    if (isNarrow) ...[
                      const SizedBox(width: VSpacing.space1),
                      VIcon(icon: VIcons.chevronRight, size: 18, color: colors.textMuted),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
