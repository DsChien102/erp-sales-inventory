import 'package:erp/core/config/wide_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:c45_design_system/design_system.dart';

import '../../data/custom_field_repository.dart';
import '../../data/models.dart';
import '../../logic/product_custom_field_group_edit_cubit.dart';
import '../../logic/product_custom_field_group_edit_state.dart';
import '../routing/product_leave_guard.dart';
import '../routing/product_subroute_page.dart';
import '../utils/product_subroute_toast.dart';
import '../widgets/custom_fields/product_custom_field_input_widget.dart';
import '../widgets/pcc/product_form_dialog.dart';
import '../widgets/unsaved_changes_confirm_sheet.dart';
import '../widgets/product_form_bottom_bar.dart';

class ProductCustomFieldGroupEditRouteArgs {
  const ProductCustomFieldGroupEditRouteArgs({
    required this.productId,
    required this.productName,
    required this.groupId,
  });

  final String productId;
  final String productName;
  final String groupId;
}

class ProductCustomFieldGroupEditPage extends StatefulWidget {
  const ProductCustomFieldGroupEditPage({
    super.key,
    required this.args,
  });

  final ProductCustomFieldGroupEditRouteArgs args;

  @override
  State<ProductCustomFieldGroupEditPage> createState() => _ProductCustomFieldGroupEditPageState();
}

class _ProductCustomFieldGroupEditPageState extends State<ProductCustomFieldGroupEditPage> {
  late final ProductCustomFieldGroupEditCubit _cubit;
  bool _leaving = false;
  Future<bool>? _asking;

  @override
  void initState() {
    super.initState();
    _cubit = ProductCustomFieldGroupEditCubit(
      customFieldRepository: GetIt.I<CustomFieldRepository>(),
    )..loadGroup(widget.args.productId, widget.args.groupId);
    ProductLeaveGuard.register(_confirmLeave);
  }

  @override
  void dispose() {
    ProductLeaveGuard.unregister(_confirmLeave);
    _cubit.close();
    super.dispose();
  }

  bool get _dirty {
    final state = _cubit.state;
    return state is ProductCustomFieldGroupEditLoaded && state.hasChanges;
  }

  /// Hỏi "Thoát mà không lưu?" khi đã sửa. Đang hỏi mà bị gọi lần nữa (hộp mở do ×, rồi Back
  /// trình duyệt) → trả lại cùng một câu hỏi, không mở hộp thứ hai.
  Future<bool> _confirmLeave() {
    if (!_dirty || _leaving) return Future.value(true);
    return _asking ??= _ask();
  }

  Future<bool> _ask() async {
    try {
      return await UnsavedChangesConfirmSheet.show(context);
    } finally {
      _asking = null;
    }
  }

  Future<void> _onPopBlocked(bool didPop) async {
    if (didPop) return;
    if (await _confirmLeave()) {
      _leaving = true;
      if (mounted) context.pop();
    }
  }

  Widget _inputs(
    BuildContext context,
    ProductCustomFieldGroupEditLoaded state, {
    required double bottomGap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: state.group.fields.map((field) {
        final input =
            state.inputs[field.fieldId] ?? ProductCustomFieldValueInput(fieldId: field.fieldId);
        return ProductCustomFieldInputWidget(
          field: field,
          input: input,
          errorText: state.validationErrors[field.fieldId],
          bottomGap: bottomGap,
          onChanged: _cubit.updateInput,
        );
      }).toList(),
    );
  }

  /// Câu lỗi tải + "Thử lại" (cả hai khuôn).
  Widget _errorBody(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(VSpacing.space6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: VSpacing.space4,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: VTypography.bodyDefault.copyWith(
                color: context.vColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            VButton(
              label: 'Thử lại',
              variant: VButtonVariant.secondary,
              onPressed: _cubit.retry,
            ),
          ],
        ),
      ),
    );
  }

  Widget _dialog(BuildContext context, ProductCustomFieldGroupEditState state) {
    final productName = widget.args.productName;
    if (state is ProductCustomFieldGroupEditLoaded) {
      final hasActive = state.group.fields.any((f) => f.isActive);
      final fields = state.group.fields;
      return ProductFormDialog(
        title: state.group.name,
        subtitle: productName,
        groups: [
          if (fields.isEmpty)
            const Padding(
              padding: EdgeInsets.all(VSpacing.space6),
              child: Center(child: VText('Không có trường thông tin nào được cấu hình.')),
            )
          else
            _inputs(context, state, bottomGap: 16), // .t2fd-cf
        ],
        footer: !hasActive
            ? null
            : ProductFormDialogFooter(
                onCancel: () => Navigator.of(context).maybePop(),
                isLoading: state.isSubmitting,
                saveEnabled: state.hasChanges,
                onSave: () => _cubit.submit(widget.args.productId),
              ),
      );
    }
    if (state is ProductCustomFieldGroupEditError) {
      return ProductFormDialog(
        title: 'Trường thông tin',
        subtitle: productName,
        groups: [SizedBox(height: 160, child: _errorBody(context, state.message))],
      );
    }
    return ProductFormDialog(
      title: 'Trường thông tin',
      subtitle: productName,
      groups: const [SizedBox(height: 160, child: Center(child: CircularProgressIndicator()))],
    );
  }

  Widget _page(BuildContext context, ProductCustomFieldGroupEditState state) {
    if (state is ProductCustomFieldGroupEditLoaded) {
      return VPageScaffold(
        title: state.group.name,
        titleStyle: VTypography.headingH3.copyWith(fontWeight: FontWeight.bold),
        subtitle: widget.args.productName,
        centerTitle: false,
        leading: hidesBackButton(context) ? null : IconButton(
          icon: const VIcon(icon: VIcons.arrowBack),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        body: state.group.fields.isEmpty
            ? const Center(child: VText('Không có trường thông tin nào được cấu hình.'))
            : ListView(
                padding: const EdgeInsets.all(VSpacing.space4),
                children: [
                  Container(
                    padding: const EdgeInsets.only(
                      top: VSpacing.space4,
                      left: VSpacing.space4,
                      right: VSpacing.space4,
                    ),
                    decoration: BoxDecoration(
                      color: context.vColors.surface,
                      borderRadius: BorderRadius.circular(VRadius.r12),
                      border: Border.all(color: context.vColors.borderDefault),
                    ),
                    child: _inputs(context, state, bottomGap: 24),
                  ),
                ],
              ),
        bottomBar: state.group.fields.every((field) => !field.isActive)
            ? null
            : ProductFormBottomBar(
                onCancel: () => Navigator.of(context).maybePop(),
                isLoading: state.isSubmitting,
                saveEnabled: state.hasChanges,
                onSave: () => _cubit.submit(widget.args.productId),
              ),
      );
    }
    if (state is ProductCustomFieldGroupEditError) {
      return VPageScaffold(
        title: 'Trường thông tin',
        showBackButton: true,
        body: _errorBody(context, state.message),
      );
    }
    return const VPageScaffold(
      title: 'Trường thông tin',
      showBackButton: true,
      body: Center(child: CircularProgressIndicator()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDialog = ProductSubrouteScope.maybeOf(context)?.isDialog ?? false;

    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<ProductCustomFieldGroupEditCubit, ProductCustomFieldGroupEditState>(
        listener: (context, state) {
          if (state is ProductCustomFieldGroupEditSuccess) {
            _leaving = true;
            popWithSuccessToast(context, 'Lưu thông tin thành công');
          } else if (state is ProductCustomFieldGroupEditLoaded && state.error != null) {
            VToast.show(
              context,
              title: 'Lỗi',
              message: state.error!,
              type: VToastType.danger,
            );
          }
        },
        builder: (context, state) {
          return PopScope(
            canPop: !_dirty || _leaving,
            onPopInvokedWithResult: (didPop, _) => _onPopBlocked(didPop),
            child: KeyedSubtree(
              key: const ValueKey('custom_field_group_edit_body'),
              child: isDialog ? _dialog(context, state) : _page(context, state),
            ),
          );
        },
      ),
    );
  }
}
