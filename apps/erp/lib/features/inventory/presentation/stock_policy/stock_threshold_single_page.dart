import 'package:erp/core/config/wide_layout.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_models.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_repository.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/stock/stock_indicator_rules.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_cubit.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_rules.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_state.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_view.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_footer.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:erp/features/inventory/presentation/stock/stock_indicator_badge.dart';
import 'package:erp/features/inventory/presentation/stock_policy/policy_fields.dart';
import 'package:erp/features/inventory/presentation/stock_policy/policy_rulers.dart';
import 'package:erp/features/inventory/presentation/stock_policy/threshold_edit_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Trang ngưỡng một sản phẩm (`/warehouse/stock-policy/product/:productId`).
/// Khổ rộng (trong `InventorySubroutePage`): hộp 560 có thước (Q3, Q13, Q28).
/// Khổ hẹp (iPhone): trang toàn màn kiểu sheet (Q27).
class StockThresholdSinglePage extends StatefulWidget {
  const StockThresholdSinglePage({
    super.key,
    required this.productId,
    this.initialName,
    this.repository,
  });

  final String productId;
  final String? initialName;
  final StockPolicyRepository? repository;

  @override
  State<StockThresholdSinglePage> createState() =>
      _StockThresholdSinglePageState();
}

class _StockThresholdSinglePageState extends State<StockThresholdSinglePage> {
  late final StockPolicyCubit _cubit;
  final TextEditingController _thresholdController = TextEditingController();
  final TextEditingController _targetController = TextEditingController();
  final FocusNode _thresholdFocusNode = FocusNode();

  bool _seeded = false;
  bool _confirmingLeave = false;
  bool _handledNotFound = false;
  String _initialThreshold = '';
  String _initialTarget = '';

  bool get _isDirty =>
      _seeded &&
      (_thresholdController.text.trim() != _initialThreshold.trim() ||
          _targetController.text.trim() != _initialTarget.trim());

  @override
  void initState() {
    super.initState();
    final repo = widget.repository ?? getIt<StockPolicyRepository>();
    _cubit = StockPolicyCubit(repository: repo);
    _cubit.load();
  }

  @override
  void dispose() {
    _thresholdController.dispose();
    _targetController.dispose();
    _thresholdFocusNode.dispose();
    _cubit.close();
    super.dispose();
  }

  StockPolicyProduct? _findProduct(StockPolicyState state) {
    return state.snapshot?.products
        .where((p) => p.productId == widget.productId)
        .firstOrNull;
  }

  void _seedIfNeeded(StockPolicyProduct product, {required bool isDialog}) {
    if (_seeded) return;
    _seeded = true;
    _initialThreshold = product.threshold?.toString() ?? '';
    _initialTarget = product.target?.toString() ?? '';
    _thresholdController.text = _initialThreshold;
    _targetController.text = _initialTarget;
    if (isDialog) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _thresholdFocusNode.requestFocus();
      });
    }
  }

  Future<void> _confirmAndClose() async {
    if (_confirmingLeave) return;
    if (!_isDirty) {
      _pop(false);
      return;
    }
    _confirmingLeave = true;
    var confirmed = false;
    await showVConfirmDialog(
      context: context,
      title: 'Bỏ thay đổi chưa lưu?',
      message: 'Các giá trị vừa sửa sẽ không được lưu.',
      cancelLabel: 'Ở lại',
      actionLabel: 'Bỏ thay đổi',
      isDestructive: true,
      onAction: () => confirmed = true,
    );
    _confirmingLeave = false;
    if (confirmed && mounted) {
      _pop(false);
    }
  }

  void _pop(bool result) {
    if (!mounted) return;
    if (context.canPop()) {
      context.pop(result);
    } else {
      context.go('/warehouse/stock-policy');
    }
  }

  Future<void> _handleSave() async {
    final ok = await _cubit.saveSingle(
      widget.productId,
      _thresholdController.text,
      _targetController.text,
    );
    if (!mounted || !ok) return;
    final rev = _cubit.state.savedRevision;
    final isDialog = InventorySubrouteScope.maybeOf(context)?.isDialog == true;
    if (!isDialog && rev != null) {
      VToast.show(
        context,
        title: 'Đã lưu chính sách · Lần $rev',
        message: '',
        type: VToastType.success,
      );
    }
    _pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final isDialog = InventorySubrouteScope.maybeOf(context)?.isDialog == true;

    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<StockPolicyCubit, StockPolicyState>(
        listener: (context, state) {
          if (state.status == StockPolicyStatus.ready &&
              state.snapshot != null) {
            final p = _findProduct(state);
            if (p != null) {
              _seedIfNeeded(p, isDialog: isDialog);
            } else if (isDialog && !_handledNotFound) {
              _handledNotFound = true;
              final messenger = ScaffoldMessenger.maybeOf(
                Navigator.of(context, rootNavigator: true).context,
              );
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                _pop(false);
                if (messenger != null && messenger.mounted) {
                  messenger.clearSnackBars();
                  messenger.showSnackBar(
                    const SnackBar(
                      content: VToast(
                        title: 'Không tìm thấy sản phẩm',
                        message: '',
                        type: VToastType.danger,
                      ),
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                    ),
                  );
                }
              });
            }
          }
        },
        builder: (context, state) {
          final product = _findProduct(state);
          if (product != null && !_seeded) {
            _seedIfNeeded(product, isDialog: isDialog);
          }

          return PopScope(
            canPop: !_isDirty,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) {
                _confirmAndClose();
              }
            },
            child: isDialog
                ? ThresholdEditDialog(
                    cubit: _cubit,
                    state: state,
                    product: product,
                    initialName: widget.initialName,
                    thresholdController: _thresholdController,
                    targetController: _targetController,
                    thresholdFocusNode: _thresholdFocusNode,
                    onChanged: () => setState(() {}),
                    onSave: _handleSave,
                    onRequestClose: _confirmAndClose,
                  )
                : _buildNarrowPage(context, state, product),
          );
        },
      ),
    );
  }

  Widget _buildNarrowPage(
    BuildContext context,
    StockPolicyState state,
    StockPolicyProduct? product,
  ) {
    final c = context.vColors;

    if (state.status == StockPolicyStatus.loading && state.snapshot == null) {
      return Scaffold(
        backgroundColor: c.background,
        appBar: VAppBar(
          title: widget.initialName ?? 'Ngưỡng tồn',
          subtitle: 'Ngưỡng tồn',
          leading: hidesBackButton(context) ? null : IconButton(
            tooltip: 'Quay lại',
            icon: VIcon(
              icon: VIcons.chevronLeft,
              size: 24,
              color: c.textPrimary,
            ),
            onPressed: _confirmAndClose,
          ),
        ),
        body: const Padding(
          padding: EdgeInsets.all(16),
          child: InventoryLoading(),
        ),
      );
    }

    if (state.status == StockPolicyStatus.loadError) {
      return Scaffold(
        backgroundColor: c.background,
        appBar: VAppBar(
          title: widget.initialName ?? 'Ngưỡng tồn',
          subtitle: 'Ngưỡng tồn',
          leading: hidesBackButton(context) ? null : IconButton(
            tooltip: 'Quay lại',
            icon: VIcon(
              icon: VIcons.chevronLeft,
              size: 24,
              color: c.textPrimary,
            ),
            onPressed: _confirmAndClose,
          ),
        ),
        body: InventoryEmpty(
          title: 'Không thể tải chính sách',
          description: state.saveError?.userMessage() ??
              'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.',
          actionLabel: 'Thử lại',
          onAction: _cubit.reload,
        ),
      );
    }

    if (product == null) {
      return Scaffold(
        backgroundColor: c.background,
        appBar: VAppBar(
          title: 'Ngưỡng tồn',
          leading: hidesBackButton(context) ? null : IconButton(
            tooltip: 'Quay lại',
            icon: VIcon(
              icon: VIcons.chevronLeft,
              size: 24,
              color: c.textPrimary,
            ),
            onPressed: _confirmAndClose,
          ),
        ),
        body: Center(
          child: Text(
            'Sản phẩm không tồn tại.',
            style: VTypography.bodyDefault.copyWith(
              fontSize: 14,
              color: c.textSecondary,
            ),
          ),
        ),
      );
    }

    final tText = _thresholdController.text;
    final gText = _targetController.text;
    final err = thresholdRowError(tText, gText, configured: product.configured);
    final blocked = singleBlocked(tText, gText, configured: product.configured);
    final bothEmpty = tText.trim().isEmpty && gText.trim().isEmpty;
    final factor = bothEmpty ? 2.0 : 1.25;
    final oldIndicators = stockIndicators(
      available: product.available,
      threshold: product.threshold,
      hasExpired: product.hasExpired,
      hasNearExpiry: product.hasNearExpiry,
    );
    final previewLabel = blocked
        ? null
        : thresholdPreviewLabel(
            product,
            threshold: int.parse(tText.trim()),
          );

    return Scaffold(
      backgroundColor: c.background,
      appBar: VAppBar(
        title: product.name,
        subtitle: 'Ngưỡng tồn',
        leading: hidesBackButton(context) ? null : IconButton(
          tooltip: 'Quay lại',
          icon: VIcon(
            icon: VIcons.chevronLeft,
            size: 24,
            color: c.textPrimary,
          ),
          onPressed: _confirmAndClose,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (state.status == StockPolicyStatus.conflict ||
              state.saveError != null) ...[
            PolicySaveAlerts(
              state: state,
              onReload: _cubit.reloadKeepingView,
            ),
            const SizedBox(height: 12),
          ],
          // .t7sgm-top (t7.css:2712-2715)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: c.surface,
              border: Border.all(color: c.borderDefault),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Khả dụng',
                      style: VTypography.caption.copyWith(
                        fontSize: 12,
                        height: 16 / 12,
                        fontWeight: FontWeight.w400,
                        color: c.textSecondary,
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          formatQuantity(product.available.toDouble()),
                          style: TextStyle(
                            fontFamily: VTypography.monoFontFamily,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            fontSize: 24, // t7.css:2714
                            height: 30 / 24,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          product.uom,
                          style: VTypography.bodyDefault.copyWith(
                            fontSize: 14, // t7.css:2715
                            fontWeight: FontWeight.w500,
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                StockIndicatorBadge(indicators: oldIndicators),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ThresholdDotRuler(
            available: product.available,
            thresholdText: tText,
            targetText: gText,
            targetValid: err == null,
            factor: factor,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ngưỡng cảnh báo',
                      style: VTypography.caption.copyWith(
                        fontSize: 12,
                        height: 16 / 12,
                        fontWeight: FontWeight.w600,
                        color: c.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    PolicyNumberField(
                      fieldKey: const Key('single_threshold_field'),
                      controller: _thresholdController,
                      unit: product.uom,
                      semanticLabel: 'Ngưỡng cảnh báo',
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mức tồn mục tiêu',
                      style: VTypography.caption.copyWith(
                        fontSize: 12,
                        height: 16 / 12,
                        fontWeight: FontWeight.w600,
                        color: c.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    PolicyNumberField(
                      fieldKey: const Key('single_target_field'),
                      controller: _targetController,
                      unit: product.uom,
                      error: err != null,
                      semanticLabel: 'Mức tồn mục tiêu',
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (err != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
              child: Text(
                err,
                style: VTypography.caption.copyWith(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w400,
                  color: c.danger,
                ),
              ),
            ),
          if (bothEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
              child: Text(
                'Nhập ngưỡng để được cảnh báo khi khả dụng xuống thấp.',
                style: VTypography.caption.copyWith(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w400,
                  color: c.textSecondary,
                ),
              ),
            ),
          if (previewLabel != null) ...[
            const SizedBox(height: 12),
            PolicyAfterCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sau khi lưu',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: c.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StockIndicatorBadge(indicators: oldIndicators),
                      const SizedBox(width: 6),
                      VIcon(
                        icon: VIcons.arrowRight,
                        size: 14,
                        color: c.textMuted,
                      ),
                      const SizedBox(width: 6),
                      PolicyAfterChip(label: previewLabel),
                    ],
                  ),
                ],
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 0),
            child: Text(
              'Thay đổi chính sách không làm đổi số tồn.',
              style: VTypography.caption.copyWith(
                fontSize: 12,
                height: 16 / 12,
                fontWeight: FontWeight.w400,
                color: c.textMuted,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(top: BorderSide(color: c.borderDefault)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: InventoryFooter(
              actions: [
                InventoryFooterAction(
                  label: 'Lưu',
                  primary: true,
                  onPressed: (!blocked && !state.saving && !state.readOnly)
                      ? _handleSave
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
