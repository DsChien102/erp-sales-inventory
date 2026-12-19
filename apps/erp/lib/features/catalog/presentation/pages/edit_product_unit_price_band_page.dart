import 'package:erp/core/config/wide_layout.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../data/models.dart';
import '../../data/product_price_repository.dart';
import '../../logic/edit_product_unit_price_band_cubit.dart';
import '../../logic/edit_product_unit_price_band_state.dart';
import '../routing/product_subroute_page.dart';
import '../utils/product_subroute_toast.dart';
import '../widgets/pcc/product_form_dialog.dart';
import '../widgets/price/edit_band_controllers.dart';
import '../widgets/price/edit_band_narrow_body.dart';
import '../widgets/price/edit_band_web_body.dart';
import '../widgets/price_band_overwrite_dialog.dart';
import '../widgets/product_form_bottom_bar.dart';

class EditProductUnitPriceBandRouteArgs {
  final ProductUnitPriceBandRowDto row;
  final String productId;
  final String productName;

  EditProductUnitPriceBandRouteArgs({
    required this.row,
    required this.productId,
    this.productName = '',
  });
}

class EditProductUnitPriceBandPage extends StatelessWidget {
  const EditProductUnitPriceBandPage({super.key, required this.args});

  final EditProductUnitPriceBandRouteArgs args;

  @override
  Widget build(BuildContext context) {
    final row = args.row;
    return BlocProvider(
      create: (_) =>
          EditProductUnitPriceBandCubit(
            productPriceRepository: GetIt.instance<ProductPriceRepository>(),
            productId: args.productId,
            productUnitId: row.productUnitId,
          )..loadInitialData(
            isNewPriceBand: row.isMissing,
            currentSourceType: row.sourceType,
            // Khung chờ lưu giá 0: không mồi ô thủ công bằng 0 (Q17).
            currentListAfterVat: row.isPending ? null : row.listAfterVat,
            currentFloorAfterVat: row.isPending ? null : row.floorAfterVat,
            currentListMarkupRatio: row.listMarkupRatio,
            currentFloorMarkupRatio: row.floorMarkupRatio,
          ),
      child: _EditBandView(args: args),
    );
  }
}

class _EditBandView extends StatefulWidget {
  const _EditBandView({required this.args});

  final EditProductUnitPriceBandRouteArgs args;

  @override
  State<_EditBandView> createState() => _EditBandViewState();
}

class _EditBandViewState extends State<_EditBandView> {
  final _controllers = EditBandControllers();

  @override
  void dispose() {
    _controllers.dispose();
    super.dispose();
  }

  void _close() {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.pop();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _onState(BuildContext context, EditProductUnitPriceBandState state) async {
    final cubit = context.read<EditProductUnitPriceBandCubit>();
    if (state is EditProductUnitPriceBandSuccess) {
      popWithSuccessToast(context, 'Đã cập nhật khung giá bán.', result: true);
    } else if (state is EditProductUnitPriceBandNeedsOverwriteConfirm) {
      final confirmed = await showPriceBandOverwriteDialog(
        context,
        existingListAfterVat: state.existingListAfterVat,
        existingFloorAfterVat: state.existingFloorAfterVat,
      );
      if (!context.mounted) return;
      if (confirmed == true) {
        cubit.confirmOverwrite();
      } else {
        cubit.cancelOverwrite();
      }
    } else if (state is EditProductUnitPriceBandLoaded && state.error != null) {
      VToast.show(context, title: 'Lỗi', message: state.error!, type: VToastType.danger);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDialog = ProductSubrouteScope.maybeOf(context)?.isDialog ?? false;
    final args = widget.args;
    final unitName = args.row.unitName;
    return BlocConsumer<EditProductUnitPriceBandCubit, EditProductUnitPriceBandState>(
      listener: _onState,
      builder: (context, state) {
        final cubit = context.read<EditProductUnitPriceBandCubit>();
        final loaded = switch (state) {
          EditProductUnitPriceBandLoaded s => s,
          EditProductUnitPriceBandNeedsOverwriteConfirm s => s.loaded,
          _ => null,
        };
        if (loaded != null) _controllers.seed(loaded);
        final submitting = loaded?.isSubmitting ?? false;
        final canSubmit = loaded?.canSubmit ?? false;

        if (isDialog) {
          return KeyedSubtree(
            key: const Key('wgt_e06_u02_fr02_00'),
            child: ProductFormDialog(
              title: 'Khung giá bán',
              // Q6: "<tên> · <tên đơn vị>" (← `main.js` formDialog của edit-band).
              subtitle: [args.productName, unitName].where((s) => s.isNotEmpty).join(' · '),
              groups: [
                if (loaded == null)
                  const SizedBox(height: 160, child: Center(child: CircularProgressIndicator()))
                else
                  EditBandWebBody(
                    state: loaded,
                    unitName: unitName,
                    controllers: _controllers,
                    cubit: cubit,
                  ),
              ],
              footer: ProductFormDialogFooter(
                onCancel: _close,
                saveKey: const Key('btn_price_band_save'),
                isLoading: submitting,
                saveEnabled: canSubmit,
                onSave: cubit.save,
              ),
            ),
          );
        }

        final colors = context.vColors;
        return VPageScaffold(
          key: const Key('wgt_e06_u02_fr02_00'),
          title: 'Khung giá bán',
          titleStyle: VTypography.headingH3.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
          subtitle: args.productName.isNotEmpty ? args.productName : null,
          centerTitle: false,
          leading: hidesBackButton(context) ? null : IconButton(
            icon: VIcon(icon: VIcons.arrowBack, color: colors.textPrimary),
            onPressed: _close,
          ),
          body: loaded == null
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(VSpacing.space4),
                  child: EditBandNarrowBody(
                    state: loaded,
                    unitName: unitName,
                    controllers: _controllers,
                    cubit: cubit,
                  ),
                ),
          bottomBar: ProductFormBottomBar(
            saveKey: const Key('btn_price_band_save'),
            onCancel: _close,
            isLoading: submitting,
            saveEnabled: canSubmit,
            onSave: cubit.save,
          ),
        );
      },
    );
  }
}
