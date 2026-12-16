import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_repository.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_create_cubit.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_create_state.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_create_narrow.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_create_wide.dart';
import 'package:erp/features/inventory/presentation/stocktake/widgets/stocktake_confirm_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// SCR-043: Tạo phiên kiểm kê kho.
class StocktakeCreatePage extends StatelessWidget {
  const StocktakeCreatePage({
    super.key,
    this.initialProductId,
    this.initialLotId,
    required this.onOpened,
    required this.onOpenConflict,
    required this.onBack,
  });

  final String? initialProductId;
  final String? initialLotId;
  final ValueChanged<String> onOpened;
  final void Function(String sessionId, StocktakeStatus status) onOpenConflict;
  final VoidCallback onBack;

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
      create: (_) => StocktakeCreateCubit(
        repository: _resolveRepo(context),
        initialProductId: initialProductId,
        initialLotId: initialLotId,
      )..load(),
      child: _StocktakeCreateView(
        onOpened: onOpened,
        onOpenConflict: onOpenConflict,
        onBack: onBack,
      ),
    );
  }
}

class _StocktakeCreateView extends StatefulWidget {
  const _StocktakeCreateView({
    required this.onOpened,
    required this.onOpenConflict,
    required this.onBack,
  });

  final ValueChanged<String> onOpened;
  final void Function(String sessionId, StocktakeStatus status) onOpenConflict;
  final VoidCallback onBack;

  @override
  State<_StocktakeCreateView> createState() => _StocktakeCreateViewState();
}

class _StocktakeCreateViewState extends State<_StocktakeCreateView> {
  final TextEditingController _reasonController = TextEditingController(
    text: 'Kiểm kê định kỳ',
  );
  final TextEditingController _scopeSearchController = TextEditingController();
  final FocusNode _scopeSearchFocusNode = FocusNode();

  @override
  void dispose() {
    _reasonController.dispose();
    _scopeSearchController.dispose();
    _scopeSearchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _confirmAndOpen(
    BuildContext context,
    StocktakeCreateState state,
  ) async {
    final cubit = context.read<StocktakeCreateCubit>();
    cubit.prepareOpenKey();
    final confirmed = await showStocktakeConfirmSheet(
      context,
      title: 'Mở phiên kiểm kê?',
      description:
          'Phiên sẽ đếm ${state.scopeLineCount} mặt hàng. Hàng vẫn bán, nhận bình thường trong lúc kiểm.',
      confirmLabel: 'Mở phiên',
    );
    if (!mounted || confirmed == null) return;
    await cubit.submitOpen();
  }

  void _pickReasonChip(String chip) {
    _reasonController.text = chip;
    _reasonController.selection = TextSelection.collapsed(offset: chip.length);
    context.read<StocktakeCreateCubit>().setReason(chip);
  }

  void _changeTarget() {
    _scopeSearchController.clear();
    context.read<StocktakeCreateCubit>().clearScopeTarget();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scopeSearchFocusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isWide = warehouseUsesWebLayout(MediaQuery.sizeOf(context));
    final cubit = context.read<StocktakeCreateCubit>();

    return BlocConsumer<StocktakeCreateCubit, StocktakeCreateState>(
      listenWhen: (prev, curr) =>
          prev.openedSessionId != curr.openedSessionId &&
          curr.openedSessionId != null,
      listener: (context, state) {
        final id = state.openedSessionId;
        if (id != null) {
          widget.onOpened(id);
        }
      },
      builder: (context, state) {
        if (isWide) {
          return StocktakeCreateWide(
            state: state,
            reasonController: _reasonController,
            scopeSearchController: _scopeSearchController,
            scopeSearchFocusNode: _scopeSearchFocusNode,
            onCrumb: () => context.go('/warehouse/stocktakes'),
            onCancel: widget.onBack,
            onRetry: cubit.load,
            onSelectScopeKind: (k) {
              _scopeSearchController.clear();
              cubit.setScopeKind(k);
            },
            onSelectProduct: cubit.selectProduct,
            onSelectLot: cubit.selectLot,
            onChangeTarget: _changeTarget,
            onSelectCounter: cubit.setCounter,
            onReasonChanged: cubit.setReason,
            onPickReasonChip: _pickReasonChip,
            onConfirmOpen: () => _confirmAndOpen(context, state),
            onOpenConflict: widget.onOpenConflict,
          );
        }

        return StocktakeCreateNarrow(
          state: state,
          reasonController: _reasonController,
          onClose: widget.onBack,
          onRetry: cubit.load,
          onSelectScopeKind: cubit.setScopeKind,
          onSelectProduct: cubit.selectProduct,
          onSelectLot: cubit.selectLot,
          onSelectCounter: cubit.setCounter,
          onReasonChanged: cubit.setReason,
          onConfirmOpen: () => _confirmAndOpen(context, state),
          onOpenConflict: widget.onOpenConflict,
        );
      },
    );
  }
}
