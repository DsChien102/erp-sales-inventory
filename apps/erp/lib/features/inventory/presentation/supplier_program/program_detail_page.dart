import 'package:erp/core/router/shell_navigation.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_detail_cubit.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_router_refresh.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_top_toast.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_detail_narrow.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_detail_wide.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_end_sheet.dart';
import 'package:erp/features/inventory/presentation/supplier_program/widgets/program_end_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ProgramDetailPage extends StatelessWidget {
  final String programId;
  final List<Widget> Function(ProgramDetail)? extraSections;

  const ProgramDetailPage({
    super.key,
    required this.programId,
    this.extraSections,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProgramDetailCubit(
        repository: getIt<SupplierProgramRepository>(),
      )..load(programId),
      child: _ProgramDetailView(
        programId: programId,
        extraSections: extraSections,
      ),
    );
  }
}

class _ProgramDetailView extends StatefulWidget {
  final String programId;
  final List<Widget> Function(ProgramDetail)? extraSections;

  const _ProgramDetailView({
    required this.programId,
    this.extraSections,
  });

  @override
  State<_ProgramDetailView> createState() => _ProgramDetailViewState();
}

class _ProgramDetailViewState extends State<_ProgramDetailView>
    with InventoryRouterRefresh<_ProgramDetailView> {
  String get programId => widget.programId;
  List<Widget> Function(ProgramDetail)? get extraSections => widget.extraSections;

  @override
  void onRouteStackChanged() {
    final path = GoRouter.maybeOf(context)
        ?.routerDelegate
        .currentConfiguration
        .uri
        .path;
    if (path == '/warehouse/supplier-programs/$programId/rebate/result') {
      context.read<ProgramDetailCubit>().refresh();
    }
  }

  void _back(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go('/warehouse/supplier-programs');
    }
  }

  void _goList(BuildContext context) {
    context.go('/warehouse/supplier-programs');
  }

  Future<void> _onEdit(BuildContext context, ProgramDetailCubit cubit) async {
    await context.push('/warehouse/supplier-programs/$programId/edit');
    if (context.mounted) {
      await cubit.refresh();
    }
  }

  Future<void> _onRecordRebate(
    BuildContext context,
    ProgramDetailCubit cubit,
  ) async {
    await context.push('/warehouse/supplier-programs/$programId/rebate');
    if (context.mounted) {
      await cubit.refresh();
    }
  }

  Future<void> _onEnd(
    BuildContext context,
    ProgramDetailCubit cubit,
    ProgramDetail detail,
    bool wide,
  ) async {
    final confirmed = wide
        ? await showProgramEndDialog(context, programName: detail.row.name)
        : await showProgramEndSheet(context, programName: detail.row.name);
    if (!confirmed || !context.mounted) return;

    final ok = await cubit.end();
    if (!context.mounted) return;
    if (ok) {
      if (wide) {
        showInventoryTopToast(context, message: 'Đã kết thúc chương trình');
      } else {
        VToast.show(
          context,
          title: 'Đã kết thúc chương trình',
          message: '',
          type: VToastType.success,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = warehouseUsesWebLayout(MediaQuery.sizeOf(context));
    final cubit = context.watch<ProgramDetailCubit>();
    final state = cubit.state;
    final detail = state.data;
    final extras = (detail != null && extraSections != null)
        ? extraSections!(detail)
        : null;

    if (wide) {
      return ProgramDetailWide(
        state: state,
        onCrumb: () => _back(context),
        onRetry: () => cubit.load(programId),
        onBackToList: () => _goList(context),
        onEnd: detail == null ? () {} : () => _onEnd(context, cubit, detail, true),
        onEdit: () => _onEdit(context, cubit),
        onRecordRebate: () => _onRecordRebate(context, cubit),
        onOpenProduct: (p) => context.push('/warehouse/stock/${p.productId}'),
        extraSections: extras,
      );
    }

    return ProgramDetailNarrow(
      state: state,
      onBack: () => _back(context),
      onRetry: () => cubit.load(programId),
      onBackToList: () => _goList(context),
      onEnd: detail == null ? () {} : () => _onEnd(context, cubit, detail, false),
      onEdit: () => _onEdit(context, cubit),
      onRecordRebate: () => _onRecordRebate(context, cubit),
      onOpenSupplier: (supId) => openShellLocation(context, '/partner/$supId'),
      onOpenProduct: (p) => context.push('/warehouse/stock/${p.productId}'),
      extraSections: extras,
    );
  }
}
