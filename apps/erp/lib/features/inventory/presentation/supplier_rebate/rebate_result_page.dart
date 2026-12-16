import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_detail_cubit.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_detail_state.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/rebate_view.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_top_toast.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/rebate_result_dialog.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/rebate_result_narrow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Màn kết quả sau khi ghi nhận chiết khấu đạt mốc — rẽ hộp web / biên lai iPhone (Q8).
class RebateResultPage extends StatefulWidget {
  const RebateResultPage({
    super.key,
    required this.programId,
    this.recorded,
  });

  final String programId;
  final RebateRecorded? recorded;

  @override
  State<RebateResultPage> createState() => _RebateResultPageState();
}

class _RebateResultPageState extends State<RebateResultPage> {
  late final ProgramDetailCubit _cubit;
  bool _toastShown = false;
  InventoryTopToastHandle? _toastHandle;

  @override
  void initState() {
    super.initState();
    _cubit = ProgramDetailCubit(
      repository: getIt<SupplierProgramRepository>(),
    )..load(widget.programId);
  }

  @override
  void dispose() {
    _toastHandle?.dismiss();
    _cubit.close();
    super.dispose();
  }

  void _maybeShowToast(ProgramDetailState state, bool isDialog) {
    final recorded = widget.recorded;
    final rebate = state.data?.rebate;
    if (recorded == null || !isDialog || _toastShown) return;
    if (state.status != ProgramDetailStatus.ready || rebate == null) return;
    _toastShown = true;
    final message = rebateRecordedToast(rebate);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _toastHandle = showInventoryTopToast(
        context,
        message: message,
        type: VToastType.success,
      );
    });
  }

  void _close(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go('/warehouse/supplier-programs/${widget.programId}');
    }
  }

  void _goWarehouse(BuildContext context) {
    context.go('/warehouse');
  }

  @override
  Widget build(BuildContext context) {
    final isDialog = InventorySubrouteScope.maybeOf(context)?.isDialog == true;
    final previewTotal = widget.recorded?.previewInventoryTotal;

    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<ProgramDetailCubit, ProgramDetailState>(
        listener: (context, state) => _maybeShowToast(state, isDialog),
        builder: (context, state) {
          _maybeShowToast(state, isDialog);
          if (isDialog) {
            return RebateResultDialog(
              state: state,
              previewInventoryTotal: previewTotal,
              onClose: () => _close(context),
              onGoWarehouse: () => _goWarehouse(context),
              onRetry: () => _cubit.load(widget.programId),
            );
          }
          return RebateResultNarrow(
            state: state,
            previewInventoryTotal: previewTotal,
            onClose: () => _close(context),
            onGoWarehouse: () => _goWarehouse(context),
            onViewProgram: () => _close(context),
            onRetry: () => _cubit.load(widget.programId),
          );
        },
      ),
    );
  }
}
