import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_repository.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_count_cubit.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_count_state.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_count_view.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_rules.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_count_narrow.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_count_wide.dart';
import 'package:erp/features/inventory/presentation/stocktake/widgets/stocktake_confirm_sheet.dart';
import 'package:erp/features/inventory/presentation/stocktake/widgets/stocktake_unexpected_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// SCR-044: Đếm mù lần đầu; không hiển thị số theo sổ ở bất kỳ nhánh widget nào.
class StocktakeCountPage extends StatelessWidget {
  const StocktakeCountPage({
    super.key,
    required this.sessionId,
    required this.onNavigate,
    required this.onBackToList,
  });

  final String sessionId;
  final void Function(String id, StocktakeStatus status, {bool finished})
  onNavigate;
  final VoidCallback onBackToList;

  StocktakeRepository _resolveRepo(BuildContext context) {
    try {
      return context.read<StocktakeRepository>();
    } catch (_) {
      return getIt<StocktakeRepository>();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => StocktakeCountCubit(
        repository: _resolveRepo(context),
        sessionId: sessionId,
      )..load(),
      child: _StocktakeCountView(
        onNavigate: onNavigate,
        onBackToList: onBackToList,
      ),
    );
  }
}

class _StocktakeCountView extends StatefulWidget {
  const _StocktakeCountView({
    required this.onNavigate,
    required this.onBackToList,
  });

  final void Function(String id, StocktakeStatus status, {bool finished})
  onNavigate;
  final VoidCallback onBackToList;

  @override
  State<_StocktakeCountView> createState() => _StocktakeCountViewState();
}

class _StocktakeCountViewState extends State<_StocktakeCountView> {
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, FocusNode> _focusNodes = {};
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _initialFocused = false;

  TextEditingController _controllerFor(String lineId, String initialText) {
    return _controllers.putIfAbsent(
      lineId,
      () => TextEditingController(text: initialText),
    );
  }

  FocusNode _focusNodeFor(String lineId) =>
      _focusNodes.putIfAbsent(lineId, () => FocusNode());

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    _controllers.clear();
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    _focusNodes.clear();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _focusNextUncounted(StocktakeCountState state, String currentLineId) {
    final nextId = stocktakeNextFocus(
      state.visibleLineIds,
      state.inputs,
      currentLineId,
    );
    if (nextId != null) {
      final node = _focusNodeFor(nextId);
      node.requestFocus();
      final ctx = node.context;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.3,
          duration: const Duration(milliseconds: 150),
        );
      }
    } else {
      _focusNodeFor(currentLineId).unfocus();
    }
  }

  Future<void> _confirmSubmit(
    BuildContext context,
    StocktakeCountCubit cubit,
  ) async {
    cubit.prepareSubmitKey();
    final confirmed = await showStocktakeConfirmSheet(
      context,
      title: 'Nộp lần đếm đầu?',
      description:
          'Sau khi nộp, số sổ và chênh lệch mới được hiển thị. Không sửa được lần đếm này.',
      confirmLabel: 'Nộp kết quả',
    );
    if (confirmed == null || !mounted) return;
    await cubit.submitFirst();
  }

  Future<void> _confirmCancel(
    BuildContext context,
    StocktakeCountCubit cubit,
  ) async {
    final reason = await showStocktakeConfirmSheet(
      context,
      title: 'Hủy phiên kiểm kê?',
      description: 'Không tạo điều chỉnh; toàn bộ lịch sử đếm được giữ.',
      withReason: true,
      reasonLabel: 'Lý do',
      reasonHint: 'Bắt buộc để lưu lịch sử quyết định.',
      confirmLabel: 'Hủy phiên',
      danger: true,
    );
    if (reason == null || !mounted) return;
    await cubit.cancel(reason);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<StocktakeCountCubit>();
    final state = cubit.state;

    return BlocListener<StocktakeCountCubit, StocktakeCountState>(
      listenWhen: (prev, curr) =>
          (prev.navigatedStatus != curr.navigatedStatus &&
              curr.navigatedStatus != null) ||
          (prev.status != curr.status &&
              curr.status == StocktakeCountStatus.ready),
      listener: (_, s) {
        final target = s.navigatedStatus;
        final sId = s.session?.id;
        if (target != null && sId != null) {
          widget.onNavigate(sId, target, finished: s.navigatedFinished);
          return;
        }
        if (!_initialFocused &&
            s.status == StocktakeCountStatus.ready &&
            s.stateChangeKind == null &&
            warehouseUsesWebLayout(MediaQuery.sizeOf(context))) {
          _initialFocused = true;
          final firstUncounted = s.visibleLines
              .where((l) => parseStocktakeCount(s.inputs[l.lineId] ?? '') == null)
              .firstOrNull;
          if (firstUncounted != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                _focusNodeFor(firstUncounted.lineId).requestFocus();
              }
            });
          }
        }
      },
      child: warehouseUsesWebLayout(MediaQuery.sizeOf(context))
          ? StocktakeCountWide(
              state: state,
              cubit: cubit,
              searchController: _searchController,
              searchFocusNode: _searchFocusNode,
              controllerFor: (id) => _controllerFor(id, state.inputs[id] ?? ''),
              focusNodeFor: _focusNodeFor,
              onBackToList: widget.onBackToList,
              onReload: cubit.load,
              onSubmit: () => _confirmSubmit(context, cubit),
              onCancel: () => _confirmCancel(context, cubit),
              onNextFocus: (id) => _focusNextUncounted(state, id),
              onUnexpectedAdded: (line) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    _focusNodeFor(line.lineId).requestFocus();
                  }
                });
              },
            )
          : StocktakeCountNarrow(
              state: state,
              cubit: cubit,
              searchController: _searchController,
              searchFocusNode: _searchFocusNode,
              controllerFor: (id) => _controllerFor(id, state.inputs[id] ?? ''),
              focusNodeFor: _focusNodeFor,
              onBackToList: widget.onBackToList,
              onReload: cubit.load,
              onSubmit: () => _confirmSubmit(context, cubit),
              onCancel: () => _confirmCancel(context, cubit),
              onOpenUnexpectedSheet: () async {
                final line = await showStocktakeUnexpectedSheet(
                  context,
                  cubit: cubit,
                );
                if (line != null && mounted) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      _focusNodeFor(line.lineId).requestFocus();
                    }
                  });
                }
              },
              onNextFocus: (id) => _focusNextUncounted(state, id),
            ),
    );
  }
}
