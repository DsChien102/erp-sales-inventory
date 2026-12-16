import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/logic/costing/cost_overview_cubit.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_canvas_sheet.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_inset_group.dart';
import 'package:flutter/material.dart';

/// Sheet chọn phương pháp tính giá vốn (SCR-072 — Q9e iPhone canvas, web giữ adaptiveSheet cũ).
Future<void> showCostMethodSheet(
  BuildContext context, {
  required CostMethod initialMethod,
  required CostOverviewCubit cubit,
}) {
  final isWide = warehouseUsesWebLayout(MediaQuery.sizeOf(context));
  if (!isWide) {
    return _showMobileCostMethodSheet(
      context,
      initialMethod: initialMethod,
      cubit: cubit,
    );
  }
  return showVAdaptiveSheet<void>(
    context: context,
    title: 'Chọn phương pháp giá vốn',
    child: _CostMethodSheetBody(
      initialMethod: initialMethod,
      cubit: cubit,
    ),
  );
}

Future<void> _showMobileCostMethodSheet(
  BuildContext context, {
  required CostMethod initialMethod,
  required CostOverviewCubit cubit,
}) {
  final selected = ValueNotifier<CostMethod>(initialMethod);
  final submitting = ValueNotifier<bool>(false);

  String cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  return showInventoryCanvasSheet<void>(
    context,
    title: 'Chọn phương pháp giá vốn',
    subtitle: 'Chỉ đổi được trước lần công bố giá vốn đầu tiên.',
    child: ValueListenableBuilder<CostMethod>(
      valueListenable: selected,
      builder: (sheetCtx, current, _) {
        final colors = sheetCtx.vColors;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16), // t7.css:2120
          child: InventoryInsetGroup(
            rows: [
              for (final m in const [CostMethod.moving, CostMethod.periodic])
                InkWell(
                  key: Key('cost_method_option_${m.name}'),
                  onTap: () {
                    if (!submitting.value) selected.value = m;
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 64), // t7.css:2122
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12, // t7.css:2122
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  methodCopy(m).$1,
                                  style: VTypography.bodyDefault.copyWith(
                                    fontSize: 15, // t7.css:2125
                                    height: 20 / 15,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2), // t7.css:2124
                                Text(
                                  cap(methodCopy(m).$2),
                                  style: VTypography.bodySmall.copyWith(
                                    fontSize: 13, // t7.css:2126
                                    height: 18 / 13,
                                    fontWeight: FontWeight.w400,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12), // t7.css:2122
                          SizedBox(
                            width: 22, // t7.css:2127
                            child: m == current
                                ? VIcon(
                                    icon: VIcons.check,
                                    size: 22, // t7.css:2128
                                    color: colors.primary,
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    ),
    footer: AnimatedBuilder(
      animation: Listenable.merge([selected, submitting]),
      builder: (footerCtx, _) {
        final canSave = !submitting.value && selected.value != initialMethod;
        return VButton(
          label: 'Lưu',
          variant: VButtonVariant.primary,
          fullWidth: true,
          isLoading: submitting.value,
          onPressed: canSave
              ? () async {
                  submitting.value = true;
                  final ok = await cubit.changeMethod(selected.value);
                  if (!footerCtx.mounted) return;
                  if (ok) {
                    Navigator.of(footerCtx).pop();
                    return;
                  }
                  submitting.value = false;
                  final msg = cubit.state.message;
                  if (msg != null && msg.isNotEmpty) {
                    VToast.show(
                      footerCtx,
                      title: msg,
                      message: '',
                      type: VToastType.danger,
                    );
                  }
                }
              : null,
        );
      },
    ),
  );
}

class _CostMethodSheetBody extends StatefulWidget {
  const _CostMethodSheetBody({
    required this.initialMethod,
    required this.cubit,
  });

  final CostMethod initialMethod;
  final CostOverviewCubit cubit;

  @override
  State<_CostMethodSheetBody> createState() => _CostMethodSheetBodyState();
}

class _CostMethodSheetBodyState extends State<_CostMethodSheetBody> {
  late CostMethod _selected;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialMethod;
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  Future<void> _save() async {
    if (_submitting || _selected == widget.initialMethod) return;
    setState(() => _submitting = true);
    final ok = await widget.cubit.changeMethod(_selected);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _submitting = false);
    final msg = widget.cubit.state.message;
    if (msg != null && msg.isNotEmpty) {
      VToast.show(
        context,
        title: msg,
        message: '',
        type: VToastType.danger,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final canSave = !_submitting && _selected != widget.initialMethod;
    return Padding(
      padding: const EdgeInsets.all(VSpacing.space4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VChoiceList<CostMethod>(
            selected: [_selected],
            choices: [
              for (final m in const [CostMethod.moving, CostMethod.periodic])
                VChoiceOption(
                  value: m,
                  label: methodCopy(m).$1,
                  helpText: _capitalize(methodCopy(m).$2),
                ),
            ],
            onChanged: (selected) {
              if (_submitting || selected.isEmpty) return;
              setState(() => _selected = selected.last);
            },
          ),
          const SizedBox(height: VSpacing.space3),
          VText(
            'Chỉ đổi được trước lần công bố giá vốn đầu tiên.',
            variant: VTextVariant.bodySmall,
            color: context.vColors.textSecondary,
          ),
          const SizedBox(height: VSpacing.space4),
          Row(
            children: [
              Expanded(
                child: VButton(
                  label: 'Quay lại',
                  variant: VButtonVariant.secondary,
                  fullWidth: true,
                  onPressed:
                      _submitting ? null : () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: VSpacing.space2),
              Expanded(
                child: VButton(
                  label: 'Lưu',
                  variant: VButtonVariant.primary,
                  fullWidth: true,
                  isLoading: _submitting,
                  onPressed: canSave ? _save : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
