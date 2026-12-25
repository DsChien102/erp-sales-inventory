import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_models.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_cubit.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_rules.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_state.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_view.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_meta_text.dart';
import 'package:erp/features/inventory/presentation/patterns/k7_edit_cell.dart';
import 'package:erp/features/inventory/presentation/stock_policy/policy_dialog_frame.dart';
import 'package:erp/features/inventory/presentation/stock_policy/policy_fields.dart';
import 'package:erp/features/inventory/presentation/stock_policy/policy_rulers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Hộp 560 sửa số ngày cận hạn mặc định hoặc riêng của một SP (Q15, Q18–Q20).
/// Trả `true` khi lưu thành công.
Future<bool?> showExpiryDaysDialog(
  BuildContext context, {
  required StockPolicyCubit cubit,
  StockPolicyProduct? product,
}) {
  return showPolicyDialog<bool>(
    context,
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: _ExpiryDaysDialogBody(
        cubit: cubit,
        product: product,
      ),
    ),
  );
}

class _ExpiryDaysDialogBody extends StatefulWidget {
  const _ExpiryDaysDialogBody({
    required this.cubit,
    this.product,
  });

  final StockPolicyCubit cubit;
  final StockPolicyProduct? product;

  @override
  State<_ExpiryDaysDialogBody> createState() => _ExpiryDaysDialogBodyState();
}

class _ExpiryDaysDialogBodyState extends State<_ExpiryDaysDialogBody> {
  late String _text;
  late String _initialText;
  final FocusNode _focusNode = FocusNode();
  bool _confirmingLeave = false;

  bool get _isProduct => widget.product != null;
  bool get _isDirty => _text.trim() != _initialText.trim();

  @override
  void initState() {
    super.initState();
    final snap = widget.cubit.state.snapshot;
    final p = widget.product;
    if (p != null) {
      final initial = p.nearExpiryDaysOverride ?? snap?.nearExpiryDays;
      _initialText = initial?.toString() ?? '';
    } else {
      _initialText = snap?.nearExpiryDays?.toString() ?? '';
    }
    _text = _initialText;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _requestClose() async {
    if (_confirmingLeave) return;
    if (!_isDirty) {
      Navigator.of(context).pop(false);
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
      Navigator.of(context).pop(false);
    }
  }

  Future<void> _save() async {
    final trimmed = _text.trim();
    final days = trimmed.isEmpty ? null : int.parse(trimmed);
    final bool ok;
    if (_isProduct) {
      ok = await widget.cubit.saveExpiryOverride(
        widget.product!.productId,
        days,
      );
    } else {
      ok = await widget.cubit.saveExpiryDefault(days);
    }
    if (ok && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _useDefault() async {
    final ok = await widget.cubit.saveExpiryOverride(
      widget.product!.productId,
      null,
    );
    if (ok && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;

    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _requestClose();
        }
      },
      child: BlocBuilder<StockPolicyCubit, StockPolicyState>(
        builder: (context, state) {
          final snap = state.snapshot;
          final p = widget.product;
          final hasOwn = p != null && p.nearExpiryDaysOverride != null;
          final err =
              _isProduct ? overrideDaysError(_text) : defaultDaysError(_text);
          final parsedDays =
              (_text.trim().isEmpty || err != null) ? null : int.tryParse(_text.trim());

          // Q19: Lưu mờ khi lỗi hoặc (mặc định | SP đã có riêng) chưa đổi.
          final savedVal = _isProduct
              ? p?.nearExpiryDaysOverride
              : snap?.nearExpiryDays;
          final unchanged =
              (_isProduct ? hasOwn : true) && (parsedDays == savedVal);
          final canSave =
              err == null && !unchanged && !state.saving && !state.readOnly;

          final productsForRuler = p != null
              ? [p]
              : (snap?.products ?? const [])
                  .where(
                    (x) => x.isLotTracked && x.nearExpiryDaysOverride == null,
                  )
                  .toList();
          final currentDays = (p?.nearExpiryDaysOverride ??
                  snap?.nearExpiryDays ??
                  30);
          final rulerView = expiryRuler(
            lots: rulerLotsOf(productsForRuler),
            days: parsedDays,
            current: currentDays,
          );

          final body = <Widget>[
            if (state.status == StockPolicyStatus.conflict ||
                state.saveError != null)
              PolicySaveAlerts(
                state: state,
                onReload: widget.cubit.reloadKeepingView,
              ),
            ExpiryTrackRuler(view: rulerView, days: parsedDays),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (_isProduct)
                  SizedBox(
                    width: 240, // t7.css:767
                    child: _buildDaysField(c, err, state),
                  )
                else
                  Expanded(child: _buildDaysField(c, err, state)),
                if (_isProduct) ...[
                  const SizedBox(width: 12),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10), // t7.css:766
                    child: Text(
                      snap?.nearExpiryDays != null
                          ? 'Mặc định: ${snap!.nearExpiryDays} ngày'
                          : 'Mặc định: chưa đặt',
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 20 / 13,
                        fontWeight: FontWeight.w400,
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (err == null)
              parsedDays == null
                  ? PolicyAfterBox(
                      child: Text(
                        'Chưa đặt: không đánh dấu lô cận hạn.',
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13,
                          height: 20 / 13,
                          fontWeight: FontWeight.w400,
                          color: c.textSecondary,
                        ),
                      ),
                    )
                  : PolicyAfterBox(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Lô cận hạn sau khi lưu',
                            style: VTypography.bodySmall.copyWith(
                              fontSize: 13,
                              height: 20 / 13,
                              fontWeight: FontWeight.w400,
                              color: c.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4), // t7.css:768
                          if (rulerView.nearLots.isEmpty)
                            Text(
                              'Không có lô nào trong khoảng này.',
                              style: VTypography.bodySmall.copyWith(
                                fontSize: 13,
                                height: 20 / 13,
                                fontWeight: FontWeight.w400,
                                color: c.textPrimary,
                              ),
                            )
                          else
                            for (final lot in rulerView.nearLots)
                              Padding(
                                padding: const EdgeInsets.only(left: 16),
                                child: Text.rich(
                                  TextSpan(
                                    style: VTypography.bodySmall.copyWith(
                                      fontSize: 13,
                                      height: 20 / 13,
                                      fontWeight: FontWeight.w400,
                                      color: c.textPrimary,
                                    ),
                                    children: [
                                      const TextSpan(text: '• '),
                                      TextSpan(
                                        text: lot.code,
                                        style: TextStyle(
                                          fontFamily: VTypography.monoFontFamily,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      if (!_isProduct)
                                        TextSpan(
                                          text: ' · ${lot.productName}',
                                        ),
                                      TextSpan(
                                        text:
                                            ' · HSD ${lot.expiryLabel} · còn ${lot.daysLeft} ngày',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                        ],
                      ),
                    ),
          ];

          return PolicyDialogFrame(
            title: _isProduct ? p!.name : 'Số ngày cận hạn mặc định',
            subtitle: _isProduct
                ? joinMeta([p!.code, 'Số ngày cận hạn riêng'])
                : 'Áp cho mọi sản phẩm không có số ngày riêng.',
            body: body,
            footer: Row(
              children: [
                if (hasOwn)
                  VButton(
                    key: const Key('expiry_dialog_use_default_btn'),
                    variant: VButtonVariant.tertiary,
                    label: 'Dùng mặc định',
                    onPressed:
                        (!state.saving && !state.readOnly) ? _useDefault : null,
                  ),
                const Spacer(),
                VButton(
                  variant: VButtonVariant.secondary,
                  label: 'Huỷ',
                  onPressed: state.saving ? null : _requestClose,
                ),
                const SizedBox(width: 8),
                VButton(
                  key: const Key('expiry_dialog_save_btn'),
                  label: 'Lưu',
                  isLoading: state.saving,
                  onPressed: canSave ? _save : null,
                ),
              ],
            ),
            onClose: _requestClose,
          );
        },
      ),
    );
  }

  Widget _buildDaysField(
    VColorScheme c,
    String? err,
    StockPolicyState state,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Số ngày cận hạn',
          style: VTypography.bodySmall.copyWith(
            fontSize: 13,
            height: 20 / 13,
            fontWeight: FontWeight.w600,
            color: c.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        K7EditCell(
          key: const Key('expiry_dialog_days_field'),
          value: _text,
          unit: 'ngày',
          errorText: err,
          focusNode: _focusNode,
          enabled: !state.saving && !state.readOnly,
          semanticLabel: 'Số ngày cận hạn',
          onChanged: (v) => setState(() => _text = v),
        ),
      ],
    );
  }
}
