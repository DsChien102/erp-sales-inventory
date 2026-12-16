import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../data/customer_price_rule_repository.dart';
import '../../data/models.dart';
import '../../logic/price_rule_detail_cubit.dart';
import '../../logic/price_rule_detail_state.dart';
import '../routing/pricing_subroute_page.dart';
import '../widgets/detail/price_rule_detail_narrow.dart';
import '../widgets/detail/price_rule_detail_prompts.dart';
import '../widgets/detail/price_rule_detail_wide.dart';

/// Vì sao mở chi tiết — để trang chi tiết tự báo toast thành công của form.
///
/// T4-F5 Review 1 (sửa kèm F3 Q25): toast phải phát trên messenger của route
/// chi tiết. Messenger gốc nằm dưới route chi tiết (iPhone bị che, web nằm dưới
/// lớp phủ) nên form không tự báo nữa. Truyền qua `extra` của `/pricing/:id`.
enum PricingDetailArrival { created, updated }

/// PR-08 — Chi tiết giá riêng + tắt / bật lại (TH-04 US-03.1…03.3, T4-F5 Q7).
class PricingDetailPage extends StatefulWidget {
  const PricingDetailPage({super.key, required this.ruleId, this.arrival});

  final String ruleId;

  /// Khác `null` → báo toast "Thành công" một lần sau frame đầu.
  final PricingDetailArrival? arrival;

  @override
  State<PricingDetailPage> createState() => _PricingDetailPageState();
}

class _PricingDetailPageState extends State<PricingDetailPage> {
  late final PriceRuleDetailCubit _cubit;
  final GlobalKey _toastHost = GlobalKey();

  @override
  void initState() {
    super.initState();
    _cubit = PriceRuleDetailCubit(
      repository: GetIt.instance<CustomerPriceRuleRepository>(),
    )..loadDetail(ruleId: widget.ruleId);
    final arrival = widget.arrival;
    if (arrival != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _showSavedToast(updated: arrival == PricingDetailArrival.updated);
      });
    }
  }

  /// Chữ giữ của form cũ (`PricingFormPage._onSuccess`).
  void _showSavedToast({required bool updated}) {
    _showToast(
      title: 'Thành công',
      message: updated ? 'Đã cập nhật giá riêng' : 'Đã tạo giá riêng thành công',
      type: VToastType.success,
    );
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  CustomerPriceRuleDetailDto? get _currentRule => switch (_cubit.state) {
    PriceRuleDetailLoaded(:final rule) => rule,
    _ => null,
  };

  void _showToast({
    required String title,
    required String message,
    required VToastType type,
  }) {
    final hostContext = _toastHost.currentContext ?? context;
    if (!hostContext.mounted) return;
    VToast.show(hostContext, title: title, message: message, type: type);
  }

  Future<void> _onBack(bool isDialog) async {
    if (isDialog) {
      await Navigator.of(context).maybePop();
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go('/pricing');
    }
  }

  Future<void> _openEdit() async {
    final rule = _currentRule;
    if (rule == null) return;
    final updated = await context.push<CustomerPriceRuleDetailDto>(
      '/pricing/${rule.id}/edit',
      extra: rule,
    );
    if (updated != null && mounted) {
      _showSavedToast(updated: true);
      await _cubit.refresh();
    }
  }

  void _openHistory() {
    final id = _currentRule?.id ?? widget.ruleId;
    context.push('/pricing/$id/history');
  }

  Future<void> _onDisable() async {
    final rule = _currentRule;
    if (rule == null) return;
    final outcome = await promptPriceRuleDisable(
      context,
      rule: rule,
      cubit: _cubit,
    );
    if (!mounted) return;
    if (outcome == PriceRulePromptOutcome.done) {
      _showToast(
        title: 'Đã tắt giá riêng',
        message: 'Giá riêng sẽ không áp dụng cho đơn hàng mới.',
        type: VToastType.success,
      );
    } else if (outcome == PriceRulePromptOutcome.failed) {
      _showToast(
        title: 'Không thể tắt giá riêng',
        message: _cubit.actionErrorMessage ?? 'Vui lòng thử lại sau.',
        type: VToastType.danger,
      );
    }
  }

  Future<void> _onReenable() async {
    final rule = _currentRule;
    if (rule == null) return;
    final outcome = await promptPriceRuleReenable(
      context,
      rule: rule,
      cubit: _cubit,
    );
    if (!mounted) return;
    if (outcome == PriceRulePromptOutcome.done) {
      _showToast(
        title: 'Bật lại giá riêng thành công',
        message: 'Giá riêng sẽ tiếp tục áp dụng cho các đơn hàng mới.',
        type: VToastType.success,
      );
    } else if (outcome == PriceRulePromptOutcome.failed) {
      _showToast(
        title: 'Không thể bật lại',
        message: _cubit.actionErrorMessage ?? 'Vui lòng thử lại sau.',
        type: VToastType.danger,
      );
    } else if (outcome == PriceRulePromptOutcome.edit) {
      await _openEdit();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDialog = PricingSubrouteScope.maybeOf(context)?.isDialog ?? false;
    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<PriceRuleDetailCubit, PriceRuleDetailState>(
        builder: (context, state) {
          return KeyedSubtree(
            key: const Key('wgt_e02_u03_fr01_01'),
            child: isDialog
                ? KeyedSubtree(
                    key: _toastHost,
                    child: PriceRuleDetailWide(
                      state: state,
                      onBack: () => _onBack(true),
                      onRetry: () => _cubit.loadDetail(ruleId: widget.ruleId),
                      onEdit: _openEdit,
                      onHistory: _openHistory,
                      onDisable: _onDisable,
                      onReenable: _onReenable,
                    ),
                  )
                : PriceRuleDetailNarrow(
                    toastHostKey: _toastHost,
                    state: state,
                    onBack: () => _onBack(false),
                    onRetry: () => _cubit.loadDetail(ruleId: widget.ruleId),
                    onEdit: _openEdit,
                    onHistory: _openHistory,
                    onDisable: _onDisable,
                    onReenable: _onReenable,
                  ),
          );
        },
      ),
    );
  }
}
