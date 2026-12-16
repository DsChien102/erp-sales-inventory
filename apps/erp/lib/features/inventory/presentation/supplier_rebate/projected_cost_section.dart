import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_repository.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/projected_cost_cubit.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/projected_cost_state.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/projected_cost_narrow.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/projected_cost_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Khối "Giá vốn dự kiến" trên P3 cho chương trình loại 3 đang chạy (ACTIVE).
class ProjectedCostSection extends StatelessWidget {
  const ProjectedCostSection({
    super.key,
    required this.programId,
    required this.products,
  });

  final String programId;
  final List<ProgramProduct> products;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProjectedCostCubit(
        rebates: getIt<SupplierRebateRepository>(),
        programId: programId,
        products: products,
      )..load(),
      child: _ProjectedCostView(products: products),
    );
  }
}

class _ProjectedCostView extends StatefulWidget {
  const _ProjectedCostView({required this.products});

  final List<ProgramProduct> products;

  @override
  State<_ProjectedCostView> createState() => _ProjectedCostViewState();
}

class _ProjectedCostViewState extends State<_ProjectedCostView> {
  final _extraController = TextEditingController();
  final _priceController = TextEditingController();

  @override
  void dispose() {
    _extraController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _syncControllers(ProjectedCostState state) {
    if (_extraController.text != state.extraText) {
      _extraController.text = state.extraText;
    }
    if (_priceController.text != state.priceText) {
      _priceController.text = state.priceText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = warehouseUsesWebLayout(MediaQuery.sizeOf(context));
    return BlocBuilder<ProjectedCostCubit, ProjectedCostState>(
      builder: (context, state) {
        _syncControllers(state);
        final cubit = context.read<ProjectedCostCubit>();
        if (wide) {
          return ProjectedCostWide(
            state: state,
            products: widget.products,
            extraController: _extraController,
            priceController: _priceController,
            onRetry: cubit.load,
            onSelectProduct: cubit.selectProduct,
            onExtraChanged: cubit.setExtraQty,
            onPriceChanged: cubit.setUnitPrice,
          );
        }
        return ProjectedCostNarrow(
          state: state,
          products: widget.products,
          extraController: _extraController,
          priceController: _priceController,
          onRetry: cubit.load,
          onSelectProduct: cubit.selectProduct,
          onExtraChanged: cubit.setExtraQty,
          onPriceChanged: cubit.setUnitPrice,
        );
      },
    );
  }
}
