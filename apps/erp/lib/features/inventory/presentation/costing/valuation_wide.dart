import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/costing/cost_overview_state.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/logic/costing/valuation_view.dart';
import 'package:erp/features/inventory/logic/supplier_program/supplier_program_rules.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_blocks.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_frame.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_tabs.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_center_card.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_icon_box.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_text_link.dart';
import 'package:erp/features/inventory/presentation/patterns/program_progress_cell.dart';
import 'package:flutter/material.dart';

/// Tab "Giá trị kho" web (≥ 1024) — Q5 (`valuation-web.js`, `t7.css:1101-1118, 1359-1374`).
class ValuationWide extends StatelessWidget {
  const ValuationWide({
    super.key,
    required this.state,
    required this.onRetryOverview,
    required this.onRetryPrograms,
    required this.onOpenRun,
    required this.onCreateMidPeriod,
    required this.onClosePeriodAction,
    required this.onChangeMethod,
    required this.onBlockerAction,
    required this.onOpenRebate,
    required this.onCreateProgram,
    required this.onOpenProgram,
    required this.onOpenAllPrograms,
  });

  final CostOverviewState state;
  final VoidCallback onRetryOverview;
  final VoidCallback onRetryPrograms;
  final ValueChanged<CostRunRow> onOpenRun;
  final VoidCallback onCreateMidPeriod;
  final ValueChanged<CostCloseAction> onClosePeriodAction;
  final VoidCallback onChangeMethod;
  final void Function(CostBlockerAction action, String? runId) onBlockerAction;
  final ValueChanged<String> onOpenRebate;
  final VoidCallback onCreateProgram;
  final ValueChanged<String> onOpenProgram;
  final VoidCallback onOpenAllPrograms;

  @override
  Widget build(BuildContext context) {
    return WarehouseWebFrame(
      active: WarehouseTab.valuation,
      child: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    final data = state.data;
    if (state.status == CostOverviewStatus.loading) {
      return WarehouseWebCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _CostCardHead(title: 'Giá vốn'),
            for (var i = 0; i < 3; i++)
              Container(
                height: 56,
                decoration: BoxDecoration(
                  color: VColors.neutral150,
                  border: Border(
                    top: BorderSide(color: context.vColors.borderDefault),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    if (state.status == CostOverviewStatus.denied) {
      return const WarehouseWebCard(
        child: InventoryCenterCard(
          icon: VIcons.lock,
          tone: InventoryIconTone.neutral,
          title: 'Bạn chưa có quyền xem giá vốn',
          description: 'Liên hệ chủ cửa hàng nếu cần.',
        ),
      );
    }

    if (state.status == CostOverviewStatus.error || data == null) {
      return WarehouseWebCard(
        child: InventoryCenterCard(
          icon: VIcons.error,
          tone: InventoryIconTone.danger,
          title: 'Không tải được dữ liệu giá vốn',
          description: 'Kiểm tra kết nối rồi thử lại.',
          action: VButton(
            label: 'Thử lại',
            variant: VButtonVariant.secondary,
            onPressed: onRetryOverview,
          ),
        ),
      );
    }

    final tasks = valuationTasks(data, state.programs);
    final closeAction = closePeriodAction(data);
    final showMid = showMidPeriodAction(data);
    final showChange = showChangeMethodAction(data);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tasks.isNotEmpty) ...[
          _TodoStrip(
            tasks: tasks,
            onOpenRunId: (id) {
              final row = data.runs.where((r) => r.runId == id).firstOrNull;
              if (row != null) onOpenRun(row);
            },
            onBlockerAction: onBlockerAction,
            onOpenRebate: onOpenRebate,
          ),
          const SizedBox(height: 16), // t7.css:1363
        ],
        _buildCostCard(context, data, closeAction, showMid, showChange),
        const SizedBox(height: 16), // t7.css:1363
        _buildProgramsCard(context),
      ],
    );
  }

  Widget _buildCostCard(
    BuildContext context,
    CostOverview data,
    CostCloseAction? closeAction,
    bool showMid,
    bool showChange,
  ) {
    final colors = context.vColors;
    final methodLabel = methodCopy(data.method).$1;
    final runs = data.runs;

    return WarehouseWebCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CostCardHead(
            title: 'Giá vốn',
            subtitle: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                VIcon(
                  icon: VIcons.info,
                  size: 16, // t7.css:1108
                  color: colors.textSecondary,
                ),
                const SizedBox(width: 6), // t7.css:1106
                Text(
                  'Chính sách: ',
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13, // --sh-fs-sm
                    height: 1.55,
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
                Text(
                  methodLabel,
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    height: 1.55,
                    fontWeight: FontWeight.w600, // t7.css:1107
                    color: colors.textPrimary,
                  ),
                ),
                if (showChange) ...[
                  Text(
                    ' · ',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      height: 1.55,
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
                  InventoryTextLink(
                    label: 'Đổi',
                    onTap: onChangeMethod,
                  ),
                ],
              ],
            ),
            actions: [
              if (showMid)
                VButton(
                  label: 'Cập nhật giữa kỳ',
                  variant: VButtonVariant.tertiary,
                  onPressed: onCreateMidPeriod,
                ),
              if (closeAction != null)
                VButton(
                  label: closeAction.label,
                  variant: VButtonVariant.secondary,
                  onPressed: () => onClosePeriodAction(closeAction),
                ),
            ],
          ),
          if (runs.isEmpty)
            const InventoryCenterCard(
              icon: VIcons.coins,
              title: 'Không có công việc giá vốn',
              description: 'Chưa có phạm vi cần cập nhật hoặc chốt kỳ.',
            )
          else
            _CostRunsTable(
              runs: runs,
              onOpenRun: onOpenRun,
            ),
        ],
      ),
    );
  }

  Widget _buildProgramsCard(BuildContext context) {
    final colors = context.vColors;
    final live = liveProgramRows(state.programs);
    final total = state.programs.length;

    Widget body;
    if (state.programsStatus == CostProgramsStatus.loading) {
      body = Column(
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              height: 56,
              decoration: BoxDecoration(
                color: VColors.neutral150,
                border: Border(
                  top: BorderSide(color: colors.borderDefault),
                ),
              ),
            ),
        ],
      );
    } else if (state.programsStatus == CostProgramsStatus.error) {
      body = InventoryCenterCard(
        icon: VIcons.error,
        tone: InventoryIconTone.danger,
        title: 'Không tải được danh sách',
        description: 'Kiểm tra kết nối rồi thử lại.',
        action: VButton(
          label: 'Thử lại',
          variant: VButtonVariant.secondary,
          onPressed: onRetryPrograms,
        ),
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ProgramsTable(
            programs: live,
            onOpenProgram: onOpenProgram,
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), // t7.css:1115
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.borderDefault)),
            ),
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: onOpenAllPrograms,
              mouseCursor: SystemMouseCursors.click,
              borderRadius: BorderRadius.circular(4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Xem tất cả $total chương trình',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13, // t7.css:1116
                      height: 1.55,
                      fontWeight: FontWeight.w600,
                      color: colors.textBrand,
                    ),
                  ),
                  const SizedBox(width: 4), // t7.css:1116
                  VIcon(
                    icon: VIcons.chevronRight,
                    size: 16, // t7.css:1117
                    color: colors.textBrand,
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return WarehouseWebCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CostCardHead(
            title: 'Chương trình nhà cung cấp',
            subtitle: state.programsStatus == CostProgramsStatus.ready
                ? Text(
                    '${live.length} đang chạy hoặc đạt mốc',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      height: 1.55,
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  )
                : null,
            actions: [
              VButton(
                label: 'Tạo chương trình',
                leading: VIcons.add,
                variant: VButtonVariant.secondary,
                onPressed: onCreateProgram,
              ),
            ],
          ),
          body,
        ],
      ),
    );
  }
}

class _TodoStrip extends StatelessWidget {
  const _TodoStrip({
    required this.tasks,
    required this.onOpenRunId,
    required this.onBlockerAction,
    required this.onOpenRebate,
  });

  final List<ValuationTask> tasks;
  final ValueChanged<String> onOpenRunId;
  final void Function(CostBlockerAction action, String? runId) onBlockerAction;
  final ValueChanged<String> onOpenRebate;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final blocked =
        tasks.where((t) => t.kind == ValuationTaskKind.blocked).toList();
    final others =
        tasks.where((t) => t.kind != ValuationTaskKind.blocked).toList();

    Widget grid;
    if (blocked.isNotEmpty && others.isNotEmpty) {
      grid = IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _BlockCard(
                task: blocked.first,
                onBlockerAction: onBlockerAction,
              ),
            ),
            const SizedBox(width: 12), // t7.css:1361
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < others.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    Expanded(child: _buildTaskCard(others[i])),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      grid = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < tasks.length; i += 2) ...[
            if (i > 0) const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: tasks[i].kind == ValuationTaskKind.blocked
                        ? _BlockCard(
                            task: tasks[i],
                            onBlockerAction: onBlockerAction,
                          )
                        : _buildTaskCard(tasks[i]),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: i + 1 < tasks.length
                        ? (tasks[i + 1].kind == ValuationTaskKind.blocked
                            ? _BlockCard(
                                task: tasks[i + 1],
                                onBlockerAction: onBlockerAction,
                              )
                            : _buildTaskCard(tasks[i + 1]))
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            text: 'Cần bạn xử lý',
            style: VTypography.bodyDefault.copyWith(
              fontSize: 14, // t7.css:1360 (--sh-fs-md)
              height: 1.55,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
            children: [
              const WidgetSpan(child: SizedBox(width: 4)), // t7.css:1360
              TextSpan(
                text: '${tasks.length}',
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 14,
                  height: 1.55,
                  fontWeight: FontWeight.w700,
                  color: colors.warning, // t7.css:1360
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8), // t7.css:1359
        grid,
      ],
    );
  }

  Widget _buildTaskCard(ValuationTask task) {
    final (icon, tone) = switch (task.kind) {
      ValuationTaskKind.publish => (VIcons.calendar, InventoryIconTone.brand),
      ValuationTaskKind.stale => (VIcons.refresh, InventoryIconTone.warn),
      ValuationTaskKind.rebate => (VIcons.coins, InventoryIconTone.warn),
      ValuationTaskKind.blocked => (VIcons.calendar, InventoryIconTone.warn),
    };
    return _TaskCard(
      icon: icon,
      tone: tone,
      title: task.title,
      description: task.description,
      actionLabel: task.actionLabel ?? 'Mở',
      onPressed: () {
        if (task.kind == ValuationTaskKind.rebate && task.programId != null) {
          onOpenRebate(task.programId!);
        } else if (task.runId != null) {
          onOpenRunId(task.runId!);
        }
      },
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.icon,
    required this.tone,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.onPressed,
  });

  final VIcons icon;
  final InventoryIconTone tone;
  final String title;
  final String description;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), // t7.css:1362
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12), // t7.css:1362
        border: Border.all(color: colors.borderDefault),
      ),
      child: Row(
        children: [
          InventoryIconBox(icon: icon, tone: tone),
          const SizedBox(width: 12), // t7.css:1362
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13, // t7.css:1204
                    height: 20 / 13,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  description,
                  style: VTypography.caption.copyWith(
                    fontSize: 12, // t7.css:1205
                    height: 18 / 12,
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          VButton(
            label: actionLabel,
            variant: VButtonVariant.secondary,
            size: VButtonSize.small,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}

class _BlockCard extends StatelessWidget {
  const _BlockCard({
    required this.task,
    required this.onBlockerAction,
  });

  final ValuationTask task;
  final void Function(CostBlockerAction action, String? runId) onBlockerAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6), // t7.css:1373
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12), // t7.css:1373
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 6), // t7.css:1374
            child: Row(
              children: [
                const InventoryIconBox(
                  icon: VIcons.calendar,
                  tone: InventoryIconTone.warn,
                ),
                const SizedBox(width: 12), // t7.css:1374
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13, // t7.css:1204
                          height: 20 / 13,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        task.description,
                        style: VTypography.caption.copyWith(
                          fontSize: 12, // t7.css:1205
                          height: 18 / 12,
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < task.blockers.length; i++) ...[
            if (i > 0) _DashedHLine(color: colors.borderDefault),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10), // t7.css:1370
              child: Row(
                children: [
                  VIcon(
                    icon: VIcons.warning,
                    size: 18, // t7.css:1372
                    color: colors.warning,
                  ),
                  const SizedBox(width: 10), // t7.css:1370
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.blockers[i].title,
                          style: VTypography.bodySmall.copyWith(
                            fontSize: 13, // t7.css:1371
                            height: 1.55,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        if (task.blockers[i].detail != null)
                          Text(
                            task.blockers[i].detail!,
                            style: VTypography.caption.copyWith(
                              fontSize: 12, // t7.css:1371
                              height: 1.55,
                              fontWeight: FontWeight.w400,
                              color: colors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (task.blockers[i].actionLabel != null) ...[
                    const SizedBox(width: 10),
                    VButton(
                      label: task.blockers[i].actionLabel!,
                      variant: VButtonVariant.secondary,
                      size: VButtonSize.small,
                      onPressed: () =>
                          onBlockerAction(task.blockers[i].action, task.runId),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CostCardHead extends StatelessWidget {
  const _CostCardHead({
    required this.title,
    this.subtitle,
    this.actions = const [],
  });

  final String title;
  final Widget? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), // t7.css:1113
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: VTypography.headingH3.copyWith(
                    fontSize: 18, // t7.css:1114
                    height: 26 / 18,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2), // t7.css:1114
                  subtitle!,
                ],
              ],
            ),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(width: 16), // t7.css:1113
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8), // t7.css:1369
                  actions[i],
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CostRunsTable extends StatelessWidget {
  const _CostRunsTable({
    required this.runs,
    required this.onOpenRun,
  });

  final List<CostRunRow> runs;
  final ValueChanged<CostRunRow> onOpenRun;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final headerStyle = VTypography.caption.copyWith(
      fontSize: 12,
      height: 18 / 12,
      fontWeight: FontWeight.w700,
      color: colors.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 40,
          decoration: BoxDecoration(
            color: colors.background,
            border: Border.symmetric(
              horizontal: BorderSide(color: colors.borderDefault),
            ),
          ),
          padding: const EdgeInsets.only(left: 16, right: 12),
          child: Row(
            children: [
              Expanded(flex: 40, child: Text('Lần tính', style: headerStyle)),
              Expanded(
                flex: 28,
                child: Text(
                  'Chênh lệch giá trị kho',
                  textAlign: TextAlign.right,
                  style: headerStyle,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(flex: 24, child: Text('Tình trạng', style: headerStyle)),
              const SizedBox(width: 32),
            ],
          ),
        ),
        for (final r in runs) _CostRunTableRow(row: r, onTap: () => onOpenRun(r)),
      ],
    );
  }
}

class _CostRunTableRow extends StatelessWidget {
  const _CostRunTableRow({required this.row, required this.onTap});

  final CostRunRow row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final meta = runStatus(row);
    final tone = meta.tone == CostStatusTone.success
        ? VComponentTone.success
        : VComponentTone.warning;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key('cost_run_row_${row.runId}'),
        onTap: onTap,
        hoverColor: colors.background,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.borderDefault)),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 40,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      runTitle(row.kind, row.periodMonth),
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 20 / 13, // t7.css:1103
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      meta.subtitle,
                      style: VTypography.caption.copyWith(
                        fontSize: 12, // t7.css:1104
                        height: 16 / 12,
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 28,
                child: Text(
                  row.valueAdjustVnd != null
                      ? signedMoney(row.valueAdjustVnd!)
                      : '—',
                  textAlign: TextAlign.right,
                  style: VTypography.monoNumeric.copyWith(
                    fontSize: 13,
                    height: 1.55,
                    fontWeight: FontWeight.w400,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                flex: 24,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: VBadge(label: meta.label, tone: tone),
                ),
              ),
              SizedBox(
                width: 32,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: VIcon(
                    icon: VIcons.chevronRight,
                    size: 18,
                    color: colors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgramsTable extends StatelessWidget {
  const _ProgramsTable({
    required this.programs,
    required this.onOpenProgram,
  });

  final List<ProgramRow> programs;
  final ValueChanged<String> onOpenProgram;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final headerStyle = VTypography.caption.copyWith(
      fontSize: 12,
      height: 18 / 12,
      fontWeight: FontWeight.w700,
      color: colors.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 40,
          decoration: BoxDecoration(
            color: colors.background,
            border: Border.symmetric(
              horizontal: BorderSide(color: colors.borderDefault),
            ),
          ),
          padding: const EdgeInsets.only(left: 16, right: 12),
          child: Row(
            children: [
              Expanded(flex: 40, child: Text('Chương trình', style: headerStyle)),
              Expanded(
                flex: 32,
                child: Text('Ưu đãi / tiến độ', style: headerStyle),
              ),
              Expanded(flex: 20, child: Text('Trạng thái', style: headerStyle)),
              const SizedBox(width: 32),
            ],
          ),
        ),
        for (final p in programs)
          _ProgramTableRow(
            program: p,
            onTap: () => onOpenProgram(p.id),
          ),
      ],
    );
  }
}

class _ProgramTableRow extends StatelessWidget {
  const _ProgramTableRow({
    required this.program,
    required this.onTap,
  });

  final ProgramRow program;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final middle = ProgramProgressCell(program: program);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key('valuation_program_row_${program.id}'),
        onTap: onTap,
        hoverColor: colors.background,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.borderDefault)),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 40,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      program.name,
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 20 / 13, // t7.css:1103
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      '${program.supplierName} · ${programKindShort(program.kind)}',
                      style: VTypography.caption.copyWith(
                        fontSize: 12, // t7.css:1104
                        height: 16 / 12,
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(flex: 32, child: middle),
              Expanded(
                flex: 20,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: VBadge(
                    label: programStatusLabel(program.status),
                    tone: programStatusTone(program.status),
                  ),
                ),
              ),
              SizedBox(
                width: 32,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: VIcon(
                    icon: VIcons.chevronRight,
                    size: 18,
                    color: colors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedHLine extends StatelessWidget {
  const _DashedHLine({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1,
      width: double.infinity,
      child: CustomPaint(painter: _DashedHLinePainter(color)),
    );
  }
}

class _DashedHLinePainter extends CustomPainter {
  const _DashedHLinePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    var x = 0.0;
    while (x < size.width) {
      final nx = (x + 4).clamp(0.0, size.width);
      canvas.drawLine(Offset(x, 0.5), Offset(nx, 0.5), paint);
      x += 7;
    }
  }

  @override
  bool shouldRepaint(_DashedHLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
