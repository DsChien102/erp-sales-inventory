import 'package:erp/core/di/injection.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_repository.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/rebate_record_cubit.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/rebate_record_state.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/rebate_rules.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/rebate_view.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/rebate_confirm_dialog.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/rebate_confirm_sheet.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/rebate_record_narrow.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/rebate_record_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Định dạng nhóm nghìn dấu chấm khi gõ số tiền VND.
class _ThousandsMoneyFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }
    final value = int.tryParse(digits);
    if (value == null) return oldValue;
    final formatted = MoneyFormatter.formatMinorPlain(value);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Màn ghi nhận chiết khấu đạt mốc (P4) — rẽ khổ web / iPhone (Q4–Q7).
class RebateRecordPage extends StatelessWidget {
  const RebateRecordPage({super.key, required this.programId});

  final String programId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RebateRecordCubit(
        rebates: getIt<SupplierRebateRepository>(),
        programs: getIt<SupplierProgramRepository>(),
        programId: programId,
      )..load(),
      child: _RebateRecordView(programId: programId),
    );
  }
}

class _RebateRecordView extends StatefulWidget {
  const _RebateRecordView({required this.programId});

  final String programId;

  @override
  State<_RebateRecordView> createState() => _RebateRecordViewState();
}

class _RebateRecordViewState extends State<_RebateRecordView> {
  final _docNoController = TextEditingController();
  final _amountController = TextEditingController();
  final _reasonController = TextEditingController();
  final _moneyFormatter = _ThousandsMoneyFormatter();

  @override
  void dispose() {
    _docNoController.dispose();
    _amountController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _syncControllers(RebateRecordState state) {
    if (_docNoController.text != state.documentNo) {
      _docNoController.text = state.documentNo;
    }
    if (_amountController.text != state.amountText) {
      _amountController.text = state.amountText;
    }
    if (_reasonController.text != state.reason) {
      _reasonController.text = state.reason;
    }
  }

  void _back(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go('/warehouse/supplier-programs/${widget.programId}');
    }
  }

  void _viewProgram(BuildContext context) {
    context.go('/warehouse/supplier-programs/${widget.programId}');
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> _pickDate(
    BuildContext context,
    RebateRecordCubit cubit,
    RebateRecordState state,
  ) async {
    final program = state.program;
    final today = _dateOnly(DateTime.now());
    final rawStart =
        program != null ? _dateOnly(program.row.startedOn) : today;
    final firstDate = rawStart.isAfter(today) ? today : rawStart;
    final initial = state.documentDate.isBefore(firstDate)
        ? firstDate
        : (state.documentDate.isAfter(today) ? today : state.documentDate);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: today,
    );
    if (picked != null && context.mounted) {
      cubit.setDocumentDate(picked);
    }
  }

  Future<void> _openConfirm(
    BuildContext context,
    RebateRecordCubit cubit,
    RebateRecordState state,
  ) async {
    final preview = state.preview;
    final amountVnd =
        parseMoneyInput(state.amountText) ?? preview?.amountVnd ?? 0;
    final affectedCount =
        preview != null ? rebateConfirmProductCount(preview) : 0;
    final wide = warehouseUsesWebLayout(MediaQuery.sizeOf(context));

    final confirmed = wide
        ? await showRebateConfirmDialog(
            context,
            amountVnd: amountVnd,
            affectedProductCount: affectedCount,
          )
        : await showRebateConfirmSheet(
            context,
            amountVnd: amountVnd,
            affectedProductCount: affectedCount,
          );
    if (!context.mounted) return;
    if (confirmed) {
      await cubit.confirm();
    } else {
      cubit.cancelConfirm();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RebateRecordCubit, RebateRecordState>(
      listenWhen: (prev, curr) =>
          (!prev.confirming && curr.confirming) ||
          (prev.status != RebateRecordStatus.recorded &&
              curr.status == RebateRecordStatus.recorded),
      listener: (context, state) {
        final cubit = context.read<RebateRecordCubit>();
        if (state.status == RebateRecordStatus.recorded) {
          final previewMatchesResult = state.preview != null &&
              state.result != null &&
              state.preview!.amountVnd == state.result!.amountVnd;
          context.go(
            '/warehouse/supplier-programs/${widget.programId}/rebate/result',
            extra: RebateRecorded(
              previewInventoryTotal: previewMatchesResult
                  ? state.preview!.inventoryPartTotal
                  : null,
            ),
          );
          return;
        }
        if (state.confirming) {
          _openConfirm(context, cubit, state);
        }
      },
      builder: (context, state) {
        _syncControllers(state);
        final cubit = context.read<RebateRecordCubit>();
        final wide = warehouseUsesWebLayout(MediaQuery.sizeOf(context));

        if (wide) {
          return RebateRecordWide(
            state: state,
            docNoController: _docNoController,
            amountController: _amountController,
            reasonController: _reasonController,
            moneyFormatter: _moneyFormatter,
            onBack: () => _back(context),
            onRetry: cubit.load,
            onViewProgram: () => _viewProgram(context),
            onDocNoChanged: cubit.setDocumentNo,
            onPickDate: () => _pickDate(context, cubit, state),
            onAmountChanged: cubit.setAmountText,
            onReasonChanged: cubit.setReason,
            onSubmit: cubit.submit,
          );
        }

        return RebateRecordNarrow(
          state: state,
          docNoController: _docNoController,
          amountController: _amountController,
          reasonController: _reasonController,
          moneyFormatter: _moneyFormatter,
          onBack: () => _back(context),
          onRetry: cubit.load,
          onViewProgram: () => _viewProgram(context),
          onDocNoChanged: cubit.setDocumentNo,
          onPickDate: () => _pickDate(context, cubit, state),
          onAmountChanged: cubit.setAmountText,
          onReasonChanged: cubit.setReason,
          onSubmit: cubit.submit,
        );
      },
    );
  }
}
