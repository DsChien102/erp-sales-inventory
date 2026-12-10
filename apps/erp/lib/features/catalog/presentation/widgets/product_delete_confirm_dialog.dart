import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/wide_layout.dart';
import '../../data/models.dart';
import '../../logic/product_soft_delete_cubit.dart';
import '../../logic/product_soft_delete_state.dart';
import 'pcc/product_lifecycle_confirm.dart';

/// Xác nhận xoá: kiểm tra điều kiện → xác nhận / không xoá được → đang xoá.
class ProductDeleteConfirmDialog extends StatelessWidget {
  const ProductDeleteConfirmDialog({
    super.key,
    required this.productId,
    required this.product,
    required this.wide,
    this.expectedVersion,
    this.onDeleted,
    this.onFailed,
  });

  static const _title = 'Xoá sản phẩm này?';
  static const _text =
      'Sản phẩm sẽ được đánh dấu đã xoá và không xuất hiện trong danh sách. '
      'Đơn hàng cũ vẫn giữ nguyên dữ liệu tại thời điểm giao dịch.';

  final String productId;
  final ProductLifecycleProduct product;
  final bool wide;
  final int? expectedVersion;

  /// Web: danh sách bên cạnh tải lại. iPhone: danh sách tự tải khi PCC đóng.
  final VoidCallback? onDeleted;
  final VoidCallback? onFailed;

  static Future<void> show(
    BuildContext context, {
    required ProductSoftDeleteCubit cubit,
    required String productId,
    required ProductLifecycleProduct product,
    int? expectedVersion,
    VoidCallback? onDeleted,
    VoidCallback? onFailed,
  }) {
    cubit.checkEligibility(productId);
    final wide = isWideLayout(context);
    final child = BlocProvider.value(
      value: cubit,
      child: ProductDeleteConfirmDialog(
        productId: productId,
        product: product,
        wide: wide,
        expectedVersion: expectedVersion,
        onDeleted: onDeleted,
        onFailed: onFailed,
      ),
    );

    if (wide) return showDialog<void>(context: context, builder: (_) => child);
    return showVBottomSheet<void>(context: context, title: _title, enableDrag: false, child: child);
  }

  void _onState(BuildContext context, ProductSoftDeleteState state) {
    if (state.status == ProductSoftDeleteStatus.success) {
      VToast.show(
        context,
        title: 'Xóa sản phẩm',
        message: 'Sản phẩm đã được xóa thành công.',
        type: VToastType.success,
      );
      final router = GoRouter.of(context);
      Navigator.of(context).pop();
      if (wide) {
        onDeleted?.call();
        router.go('/products/items');
      } else if (router.canPop()) {
        router.pop(true); // đóng PCC, danh sách tải lại
      } else {
        router.go('/products/items');
      }
    } else if (state.status == ProductSoftDeleteStatus.error) {
      VToast.show(
        context,
        title: 'Lỗi',
        message: state.errorMessage ?? 'Có lỗi xảy ra.',
        type: VToastType.danger,
      );
      Navigator.of(context).pop();
      onFailed?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductSoftDeleteCubit, ProductSoftDeleteState>(
      listener: _onState,
      builder: (context, state) {
        final deleting =
            state.status == ProductSoftDeleteStatus.deleting ||
            state.status == ProductSoftDeleteStatus.success;
        // Đang xoá thì không đóng được (nền mờ, nút Back, vuốt).
        return PopScope(
          canPop: state.status != ProductSoftDeleteStatus.deleting,
          child: _content(context, state, deleting),
        );
      },
    );
  }

  Widget _content(BuildContext context, ProductSoftDeleteState state, bool deleting) {
    void close() => Navigator.of(context).pop();
    VButton button(String label, VoidCallback onPressed, {bool danger = false}) => VButton(
      label: label,
      variant: danger ? VButtonVariant.primary : VButtonVariant.secondary,
      tone: danger ? VComponentTone.danger : null,
      fullWidth: !wide,
      onPressed: onPressed,
    );

    final eligibility = state.eligibility;
    String? text;
    Widget? extra;
    String? busy;
    var actions = const <Widget>[];

    if (deleting) {
      busy = 'Đang xóa...';
    } else if (state.status != ProductSoftDeleteStatus.eligibilityChecked || eligibility == null) {
      busy = 'Đang kiểm tra điều kiện...';
      if (wide) actions = [button('Huỷ', close)];
    } else if (!eligibility.canDelete) {
      text = 'Sản phẩm "${product.name}" không thể xóa vì:';
      extra = _Issues(eligibility.issues);
      actions = [button('Đóng', close)];
    } else {
      text = _text;
      final hasWarnings = eligibility.issues.isNotEmpty;
      if (hasWarnings) {
        extra = ProductWarnBox(
          title: 'Lưu ý',
          items: [for (final issue in eligibility.issues) issue.message],
        );
      }
      final delete = button(
        'Xoá sản phẩm',
        () => context.read<ProductSoftDeleteCubit>().deleteProduct(
          productId: productId,
          confirmAcknowledgeWarnings: hasWarnings,
          expectedVersion: expectedVersion,
        ),
        danger: true,
      );
      final cancel = button('Huỷ', close);
      // Web: "Huỷ" | chính. iPhone: chính trên, "Huỷ" dưới.
      actions = wide ? [cancel, delete] : [delete, cancel];
    }

    if (wide) {
      return ProductLifecycleDialog(
        title: _title,
        icon: VIcons.delete,
        product: product,
        text: text,
        extra: extra,
        busy: busy,
        actions: actions,
        canClose: !deleting,
      );
    }
    return ProductLifecycleSheet(
      product: product,
      text: text,
      extra: extra,
      busy: busy,
      actions: actions,
    );
  }
}

class _Issues extends StatelessWidget {
  const _Issues(this.issues);

  final List<ProductDeletionIssueDto> issues;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final issue in issues)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: VSpacing.space2,
              children: [
                VIcon(icon: VIcons.error, size: 16, color: colors.danger),
                Expanded(
                  child: Text(
                    issue.message,
                    style: VTypography.bodySmall.copyWith(
                      color: colors.danger,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
