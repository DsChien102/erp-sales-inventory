import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/widgets/profile_block/profile_block.dart';
import 'package:flutter/material.dart';

import '../../data/receivable_models.dart';
import '../../data/receivable_repository.dart';
import '../../logic/receivable_format.dart';
import '../receivable_navigation.dart';
import 'receivable_parts.dart';

/// PT-07: khối Công nợ ở hồ sơ khách (TH-06 EP-04).
class CustomerReceivableSummaryCard extends StatefulWidget {
  const CustomerReceivableSummaryCard({
    super.key,
    required this.customerId,
    this.repository,
    this.today,
    this.layout = ProfileBlockLayout.narrow,
    this.first = false,
  });

  final String customerId;
  final ReceivableRepository? repository;
  final DateTime? today;
  final ProfileBlockLayout layout;
  final bool first;

  @override
  State<CustomerReceivableSummaryCard> createState() => _CustomerReceivableSummaryCardState();
}

class _CustomerReceivableSummaryCardState extends State<CustomerReceivableSummaryCard> {
  bool _loading = true;
  bool _hasError = false;
  CustomerReceivableSummary? _summary;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant CustomerReceivableSummaryCard old) {
    super.didUpdateWidget(old);
    if (old.customerId != widget.customerId) {
      _loading = true;
      _hasError = false;
      _summary = null;
      _load();
    }
  }

  Future<void> _load() async {
    final id = widget.customerId;
    if (mounted) {
      setState(() {
        _loading = true;
        _hasError = false;
      });
    }
    try {
      final repo = widget.repository ?? getIt<ReceivableRepository>();
      final s = await repo.getSummary(id);
      if (mounted && id == widget.customerId) {
        setState(() {
          _summary = s;
          _loading = false;
        });
      }
    } on Object {
      if (mounted && id == widget.customerId) {
        setState(() {
          _hasError = true;
          _loading = false;
        });
      }
    }
  }

  Future<void> _open() async {
    await openCustomerReceivable(context, widget.customerId);
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      if (widget.layout == ProfileBlockLayout.narrow) {
        return const SizedBox.shrink();
      }
      return ProfileBlock(
        layout: ProfileBlockLayout.wide,
        title: 'Công nợ',
        icon: VIcons.accountBalanceWallet,
        first: widget.first,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            VSkeleton(height: 32, width: 160),
            SizedBox(height: 8),
            VSkeleton(height: 14, width: 110),
          ],
        ),
      );
    }

    final s = _summary;
    if (_hasError || s == null) return const SizedBox.shrink();

    final colors = context.vColors;
    final has = s.outstandingMinor > 0;
    final sub = has
        ? 'Còn nợ ${formatVnd(s.outstandingMinor)} · ${s.openOrderCount} đơn'
        : 'Không còn nợ';
    final due = has && s.maxOverdueDays > 0
        ? customerDueLabel(
            maxOverdueDays: s.maxOverdueDays,
            nextDueDate: null,
            today: widget.today ?? DateTime.now(),
          )
        : null;

    if (widget.layout == ProfileBlockLayout.wide) {
      return ProfileBlock(
        layout: ProfileBlockLayout.wide,
        title: 'Công nợ',
        icon: VIcons.accountBalanceWallet,
        first: widget.first,
        trailing: ProfileBlockLink(label: 'Xem', onTap: _open),
        child: InkWell(
          key: const Key('wgt_pt07_receivable_card'),
          onTap: _open,
          borderRadius: BorderRadius.circular(VRadius.r6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (has) ...[
                Text(
                  formatVnd(s.outstandingMinor),
                  style: VTypography.headingH2Mono.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Còn nợ · ${s.openOrderCount} đơn',
                  style: VTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
                    fontFeatures: tabularFigures,
                  ),
                ),
              ] else
                Text(
                  'Không còn nợ',
                  style: VTypography.bodySmall.copyWith(color: colors.textSecondary),
                ),
              if (due != null) ...[
                const SizedBox(height: 6),
                ReceivableDueBadge(due),
              ],
            ],
          ),
        ),
      );
    }

    return ProfileBlock(
      layout: ProfileBlockLayout.narrow,
      first: widget.first,
      padding: EdgeInsets.zero,
      child: Semantics(
        button: true,
        container: true,
        label: ['Công nợ', sub, if (due != null) due.text].join(', '),
        excludeSemantics: true,
        child: InkWell(
          key: const Key('wgt_pt07_receivable_card'),
          onTap: _open,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: VSpacing.minTouchTarget),
            child: Padding(
              padding: const EdgeInsets.all(VSpacing.space4),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: has ? colors.warningBg : colors.successBg,
                      borderRadius: BorderRadius.circular(VRadius.iconBox),
                    ),
                    child: Center(
                      child: VIcon(
                        icon: VIcons.accountBalanceWallet,
                        size: 20,
                        color: has ? colors.warning : colors.success,
                      ),
                    ),
                  ),
                  const SizedBox(width: VSpacing.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Công nợ',
                          style: VTypography.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          sub,
                          style: VTypography.bodyDefault.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                            fontFeatures: tabularFigures,
                          ),
                        ),
                        if (due != null) ...[
                          const SizedBox(height: 2),
                          ReceivableDueBadge(due),
                        ],
                      ],
                    ),
                  ),
                  VIcon(icon: VIcons.chevronRight, size: 20, color: colors.textMuted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
