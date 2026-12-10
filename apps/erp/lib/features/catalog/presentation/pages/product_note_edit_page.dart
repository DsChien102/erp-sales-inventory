import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/catalog/presentation.dart';

import '../../../../core/di/injection.dart';
import '../../data/product_repository.dart';
import '../../logic/product_note_edit_cubit.dart';
import '../routing/product_subroute_page.dart';
import '../utils/product_subroute_toast.dart';
import '../widgets/pcc/product_form_dialog.dart';
import '../widgets/product_form_bottom_bar.dart';

class ProductNoteEditRouteArgs {
  final ProductListItemModel product;
  final String? currentNote;

  const ProductNoteEditRouteArgs({
    required this.product,
    this.currentNote,
  });
}

class ProductNoteEditPage extends StatefulWidget {
  const ProductNoteEditPage({
    super.key,
    required this.args,
  });

  final ProductNoteEditRouteArgs args;

  @override
  State<ProductNoteEditPage> createState() => _ProductNoteEditPageState();
}

class _ProductNoteEditPageState extends State<ProductNoteEditPage> {
  late final TextEditingController _noteController;
  late final ProductNoteEditCubit _cubit;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.args.currentNote);
    final product = widget.args.product;
    _cubit = ProductNoteEditCubit(
      productRepository: getIt<ProductRepository>(),
      productId: product.id,
      productName: product.name,
      tradeName: product.tradeName,
      sku: product.sku,
      barcode: product.barcode,
      description: product.description,
      expectedVersion: product.version,
      initialNote: widget.args.currentNote,
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    _cubit.close();
    super.dispose();
  }

  Widget _fields(BuildContext context) {
    final colors = context.vColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VText(
          'Ghi chú riêng cho chính bạn. Không hiển thị cho khách hàng.',
          variant: VTextVariant.bodyDefault,
          color: colors.textSecondary,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        const VGap.md(),
        VTextArea(
          key: const Key('input_product_note'),
          controller: _noteController,
          maxLines: 6,
          maxLength: 500,
          hintText: 'Ví dụ: Hàng nhập từ NCC A, khách hay hỏi tên cũ ABC...',
          onChanged: _cubit.noteChanged,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final dynamicColors = context.vColors;
    final isDialog = ProductSubrouteScope.maybeOf(context)?.isDialog ?? false;

    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<ProductNoteEditCubit, ProductNoteEditState>(
        listenWhen: (prev, curr) => prev.status != curr.status,
        listener: (context, state) {
          if (state.status == ProductNoteEditStatus.success) {
            popWithSuccessToast(context, 'Đã lưu ghi chú sản phẩm', result: true);
          } else if (state.status == ProductNoteEditStatus.failure && state.errorMessage != null) {
            VToast.show(
              context,
              title: 'Lỗi',
              message: state.errorMessage!,
              type: VToastType.danger,
            );
          }
        },
        builder: (context, state) {
          final submitting = state.status == ProductNoteEditStatus.submitting;
          if (isDialog) {
            return KeyedSubtree(
              key: const Key('wgt_note_edit_page'),
              child: ProductFormDialog(
                title: 'Ghi chú',
                subtitle: widget.args.product.name,
                groups: [_fields(context)],
                footer: ProductFormDialogFooter(
                  onCancel: submitting ? null : () => Navigator.of(context).maybePop(),
                  saveKey: const Key('btn_note_save'),
                  isLoading: submitting,
                  saveEnabled: _cubit.hasChanges,
                  onSave: _cubit.submit,
                ),
              ),
            );
          }
          return GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            behavior: HitTestBehavior.translucent,
            child: Scaffold(
              key: const Key('wgt_note_edit_page'),
              backgroundColor: dynamicColors.background,
              appBar: VAppBar(
                showBackButton: true,
                title: 'Ghi chú',
                titleStyle: VTypography.headingH3.copyWith(
                  color: dynamicColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
                subtitle: widget.args.product.name,
              ),
              body: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [_fields(context)],
              ),
              bottomNavigationBar: ProductFormBottomBar(
                onCancel: submitting ? null : () => context.pop(),
                saveKey: const Key('btn_note_save'),
                isLoading: submitting,
                saveEnabled: _cubit.hasChanges,
                onSave: _cubit.submit,
              ),
            ),
          );
        },
      ),
    );
  }
}
