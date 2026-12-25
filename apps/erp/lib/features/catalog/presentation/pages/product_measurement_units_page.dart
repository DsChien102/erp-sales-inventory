import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:erp/features/catalog/data/measurement_unit_repository.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/catalog/presentation.dart';

import '../routing/product_subroute_page.dart';
import '../widgets/pcc/product_form_dialog.dart';
import '../widgets/product_conversion_unit_deactivate_confirm_dialog.dart';
import '../widgets/product_conversion_unit_delete_blocked_dialog.dart';
import '../widgets/product_conversion_unit_delete_confirm_dialog.dart';
import '../widgets/product_conversion_unit_reactivate_confirm_dialog.dart';
import '../widgets/units/units_form_controller.dart';
import '../widgets/units/units_narrow_body.dart';
import '../widgets/units/units_web_body.dart';

class ProductMeasurementUnitsRouteArgs {
  final ProductListItemModel product;
  const ProductMeasurementUnitsRouteArgs({required this.product});
}

class ProductMeasurementUnitsPage extends StatelessWidget {
  const ProductMeasurementUnitsPage({
    super.key,
    required this.product,
  });

  final ProductListItemModel product;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductMeasurementUnitsCubit(
        measurementUnitRepository: GetIt.instance<MeasurementUnitRepository>(),
      )..init(product.id, product.baseUnit),
      child: _ProductMeasurementUnitsView(product: product),
    );
  }
}

class _ProductMeasurementUnitsView extends StatefulWidget {
  const _ProductMeasurementUnitsView({required this.product});

  final ProductListItemModel product;

  @override
  State<_ProductMeasurementUnitsView> createState() => _ProductMeasurementUnitsViewState();
}

/// Một State cho hộp web và trang iPhone: kéo cửa sổ qua 840 không mất chữ đang gõ.
class _ProductMeasurementUnitsViewState extends State<_ProductMeasurementUnitsView> {
  final _baseUnitController = TextEditingController();
  final _conversionUnitNameController = TextEditingController();
  final _conversionUnitRatioController = TextEditingController();
  late final UnitsFormController _form;

  /// Trạng thái đã xử lý: `listener` nhận cả lần đổi của trường kia, không được báo lại.
  ProductMeasurementUnitsStatus _seenSave = ProductMeasurementUnitsStatus.initial;
  ProductMeasurementUnitsStatus _seenMutation = ProductMeasurementUnitsStatus.initial;

  @override
  void initState() {
    super.initState();
    _form = UnitsFormController(
      baseUnit: _baseUnitController,
      convName: _conversionUnitNameController,
      convRate: _conversionUnitRatioController,
      onStartBase: () => setState(() => _form.editingBase = true),
      onCancelBase: () => setState(() => _form.editingBase = false),
      onSaveBase: _onSaveBaseUnit,
      onStartAdd: () => setState(() => _form.adding = true),
      onCancelAdd: () => setState(() => _form.adding = false),
      onSubmitAdd: _onSubmitConversion,
    );
  }

  @override
  void dispose() {
    _baseUnitController.dispose();
    _conversionUnitNameController.dispose();
    _conversionUnitRatioController.dispose();
    super.dispose();
  }

  void _toastError(String message) {
    VToast.show(context, title: 'Lỗi', message: message, type: VToastType.danger);
  }

  void _onSaveBaseUnit() {
    final state = context.read<ProductMeasurementUnitsCubit>().state;
    final text = _baseUnitController.text.trim().toLowerCase();
    if (text.isEmpty) {
      _toastError('Vui lòng nhập tên đơn vị cơ sở');
      return;
    }
    final cubit = context.read<ProductMeasurementUnitsCubit>();
    final existingUnit = state.tenantUnits.where((u) => u.name.toLowerCase() == text).firstOrNull;
    if (existingUnit != null) {
      cubit.setBaseUnitExisting(existingUnit.id, existingUnit.name);
    } else {
      cubit.setBaseUnitNew(text);
    }
  }

  void _onSubmitConversion() {
    final state = context.read<ProductMeasurementUnitsCubit>().state;
    final name = _conversionUnitNameController.text.trim().toLowerCase();
    final ratio = double.tryParse(_conversionUnitRatioController.text.trim());
    if (name.isEmpty) {
      _toastError('Vui lòng nhập tên đơn vị');
      return;
    }
    if (ratio == null || ratio <= 0) {
      _toastError('Tỷ lệ quy đổi phải > 0');
      return;
    }
    final baseUnitName = state.baseUnitName;
    if (baseUnitName != null && isSameMeasurementUnitName(name, baseUnitName)) {
      _toastError('Không thể dùng đơn vị cơ sở làm đơn vị quy đổi');
      return;
    }
    context.read<ProductMeasurementUnitsCubit>().addConversionUnit(name, ratio);
  }

  void _toggle(ProductUnitDto unit) {
    final cubit = context.read<ProductMeasurementUnitsCubit>();
    if (unit.isActive) {
      ProductConversionUnitDeactivateConfirmDialog.show(
        context,
        unitName: unit.name,
        onConfirm: () => cubit.deactivateConversionUnit(unit.id),
      );
    } else {
      ProductConversionUnitReactivateConfirmDialog.show(
        context,
        unitName: unit.name,
        onConfirm: () => cubit.reactivateConversionUnit(unit.id),
      );
    }
  }

  void _delete(ProductUnitDto unit) {
    final cubit = context.read<ProductMeasurementUnitsCubit>();
    ProductConversionUnitDeleteConfirmDialog.show(
      context,
      unitName: unit.name,
      onConfirm: () => cubit.deleteConversionUnit(unit.id),
    );
  }

  void _close() {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.pop();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _onSaveSuccess(String message) {
    VToast.show(context, title: 'Thành công', message: message, type: VToastType.success);
  }

  @override
  Widget build(BuildContext context) {
    final dynamicColors = context.vColors;
    final isDialog = ProductSubrouteScope.maybeOf(context)?.isDialog ?? false;

    return BlocConsumer<ProductMeasurementUnitsCubit, ProductMeasurementUnitsState>(
      listenWhen: (previous, current) =>
          previous.saveStatus != current.saveStatus ||
          previous.unitMutationStatus != current.unitMutationStatus ||
          previous.deleteBlockedUnitId != current.deleteBlockedUnitId,
      listener: (context, state) {
        final saveChanged = state.saveStatus != _seenSave;
        final mutationChanged = state.unitMutationStatus != _seenMutation;
        _seenSave = state.saveStatus;
        _seenMutation = state.unitMutationStatus;

        if (saveChanged && state.saveStatus == ProductMeasurementUnitsStatus.success) {
          setState(() {
            _form.editingBase = false;
          });
          _onSaveSuccess('Đã lưu đơn vị cơ sở');
        } else if (saveChanged && state.saveStatus == ProductMeasurementUnitsStatus.failure) {
          _toastError(state.errorMessage ?? 'Có lỗi xảy ra');
        }

        if (mutationChanged && state.unitMutationStatus == ProductMeasurementUnitsStatus.success) {
          setState(() {
            _form.adding = false;
            _conversionUnitNameController.clear();
            _conversionUnitRatioController.clear();
          });
          _onSaveSuccess('Đã cập nhật đơn vị quy đổi');
        }
        if (mutationChanged && state.unitMutationStatus == ProductMeasurementUnitsStatus.failure) {
          final blockedUnitId = state.deleteBlockedUnitId;
          if (blockedUnitId != null) {
            final cubit = context.read<ProductMeasurementUnitsCubit>();
            ProductConversionUnitDeleteBlockedDialog.show(
              context,
              message:
                  state.errorMessage ??
                  'Không thể xóa đơn vị này vì đã có dữ liệu phụ thuộc. '
                      'Hãy dùng "Tắt đơn vị" để bảo toàn lịch sử.',
              onDeactivate: () {
                cubit.clearDeleteBlocked();
                cubit.deactivateConversionUnit(blockedUnitId);
              },
            );
            cubit.clearDeleteBlocked();
          } else {
            _toastError(state.errorMessage ?? 'Có lỗi xảy ra');
          }
        }
      },
      builder: (context, state) {
        final cubit = context.read<ProductMeasurementUnitsCubit>();

        if (isDialog) {
          return ProductFormDialog(
            title: 'Đơn vị đo lường',
            subtitle: widget.product.name,
            // Không chân: "Lưu" / "Thêm" trong từng biểu mẫu đã ghi ngay, đóng bằng ×.
            groups: [
              Padding(
                padding: const EdgeInsets.only(bottom: VSpacing.space4),
                child: UnitsWebBody(
                  state: state,
                  form: _form,
                  onToggle: _toggle,
                  onDelete: _delete,
                  onRetry: cubit.retry,
                ),
              ),
            ],
          );
        }

        final narrow = UnitsNarrowBody(
          state: state,
          form: _form,
          onToggle: _toggle,
          onDelete: _delete,
          onRetry: cubit.retry,
        );
        return VPageScaffold(
          title: 'Đơn vị đo lường',
          titleStyle: VTypography.headingH3.copyWith(
            color: dynamicColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
          subtitle: widget.product.name,
          // Luôn có ←: màn không có chân nên đây là lối ra duy nhất.
          leading: IconButton(
            icon: VIcon(icon: VIcons.arrowBack, color: dynamicColors.textPrimary),
            onPressed: _close,
          ),
          body: state.unitsStatus == ProductMeasurementUnitsStatus.success
              ? SingleChildScrollView(child: narrow)
              : narrow,
        );
      },
    );
  }
}
