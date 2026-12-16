import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_repository.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_recount_cubit.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_recount_state.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_rules.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_recount_narrow.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_recount_wide.dart';
import 'package:erp/features/inventory/presentation/stocktake/widgets/stocktake_confirm_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// SCR-045: Chênh lệch và đếm lại một vòng trước khi ghi nhận điều chỉnh tồn kho.
class StocktakeRecountPage extends StatelessWidget {
  const StocktakeRecountPage({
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
      create: (_) => StocktakeRecountCubit(
        repository: _resolveRepo(context),
        sessionId: sessionId,
      )..load(),
      child: _StocktakeRecountView(
        onNavigate: onNavigate,
        onBackToList: onBackToList,
      ),
    );
  }
}

class _StocktakeRecountView extends StatefulWidget {
  const _StocktakeRecountView({
    required this.onNavigate,
    required this.onBackToList,
  });

  final void Function(String id, StocktakeStatus status, {bool finished})
  onNavigate;
  final VoidCallback onBackToList;

  @override
  State<_StocktakeRecountView> createState() => _StocktakeRecountViewState();
}

class _StocktakeRecountViewState extends State<_StocktakeRecountView> {
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, FocusNode> _focusNodes = {};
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
    super.dispose();
  }

  void _keepFirst(StocktakeRecountCubit cubit, StocktakeLine line) {
    cubit.applySameAsFirst(line);
    final first = line.firstQty;
    if (first != null) {
      _controllerFor(line.lineId, '').text = formatQuantity(first.toDouble());
    }
  }

  void _focusNextUncounted(StocktakeRecountState state, String currentLineId) {
    final lines = state.varianceLines;
    final startIdx = lines.indexWhere((l) => l.lineId == currentLineId);
    if (startIdx < 0) return;
    for (var i = startIdx + 1; i < lines.length; i++) {
      final line = lines[i];
      if (parseStocktakeCount(state.inputs[line.lineId] ?? '') == null) {
        final node = _focusNodeFor(line.lineId);
        node.requestFocus();
        final ctx = node.context;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            alignment: 0.3,
            duration: const Duration(milliseconds: 150),
          );
        }
        return;
      }
    }
    _focusNodeFor(currentLineId).unfocus();
  }

  Future<void> _confirmSubmit(
    BuildContext context,
    StocktakeRecountCubit cubit,
  ) async {
    cubit.prepareSubmitKey();
    final confirmed = await showStocktakeConfirmSheet(
      context,
      title: 'Ghi nhận điều chỉnh?',
      description:
          'Kết quả đếm lại được lưu, không sửa được. Dòng còn lệch được điều chỉnh vào tồn kho theo số đếm.',
      confirmLabel: 'Ghi nhận',
    );
    if (confirmed == null || !mounted) return;
    await cubit.submitRecount();
  }

  Future<void> _confirmCancel(
    BuildContext context,
    StocktakeRecountCubit cubit,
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
    final cubit = context.watch<StocktakeRecountCubit>();
    final state = cubit.state;

    return BlocListener<StocktakeRecountCubit, StocktakeRecountState>(
      listenWhen: (prev, curr) =>
          (prev.navigatedStatus != curr.navigatedStatus &&
              curr.navigatedStatus != null) ||
          (prev.status != curr.status &&
              curr.status == StocktakeRecountStatus.ready),
      listener: (_, s) {
        final target = s.navigatedStatus;
        final sId = s.session?.id;
        if (target != null && sId != null) {
          widget.onNavigate(sId, target, finished: s.navigatedFinished);
          return;
        }
        if (!_initialFocused &&
            s.status == StocktakeRecountStatus.ready &&
            s.stateChangeKind == null &&
            warehouseUsesWebLayout(MediaQuery.sizeOf(context))) {
          _initialFocused = true;
          final firstEmpty = s.varianceLines
              .where(
                (l) => parseStocktakeCount(s.inputs[l.lineId] ?? '') == null,
              )
              .firstOrNull;
          if (firstEmpty != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                _focusNodeFor(firstEmpty.lineId).requestFocus();
              }
            });
          }
        }
      },
      child: warehouseUsesWebLayout(MediaQuery.sizeOf(context))
          ? StocktakeRecountWide(
              state: state,
              cubit: cubit,
              controllerFor: (id) => _controllerFor(id, state.inputs[id] ?? ''),
              focusNodeFor: _focusNodeFor,
              onBackToList: widget.onBackToList,
              onReload: cubit.load,
              onSubmit: () => _confirmSubmit(context, cubit),
              onCancel: () => _confirmCancel(context, cubit),
              onKeepFirst: (line) => _keepFirst(cubit, line),
              onNextFocus: (id) => _focusNextUncounted(state, id),
            )
          : StocktakeRecountNarrow(
              state: state,
              cubit: cubit,
              controllerFor: (id) => _controllerFor(id, state.inputs[id] ?? ''),
              focusNodeFor: _focusNodeFor,
              onBackToList: widget.onBackToList,
              onReload: cubit.load,
              onSubmit: () => _confirmSubmit(context, cubit),
              onCancel: () => _confirmCancel(context, cubit),
              onKeepFirst: (line) => _keepFirst(cubit, line),
              onNextFocus: (id) => _focusNextUncounted(state, id),
            ),
    );
  }
}
