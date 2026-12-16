import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_form_cubit.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_form_draft.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_form_state.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_top_toast.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_end_sheet.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_filter_sheet.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_form_narrow.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_form_wide.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_product_picker_sheet.dart';
import 'package:erp/features/inventory/presentation/supplier_program/widgets/program_end_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ProgramFormPage extends StatelessWidget {
  final String? supplierId;
  final String? productId;
  final String? programId;

  const ProgramFormPage.create({
    super.key,
    this.supplierId,
    this.productId,
  }) : programId = null;

  const ProgramFormPage.edit({
    super.key,
    required String this.programId,
  })  : supplierId = null,
        productId = null;

  bool get isEdit => programId != null;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = ProgramFormCubit(
          repository: getIt<SupplierProgramRepository>(),
        );
        if (programId != null) {
          cubit.startEdit(programId!);
        } else {
          cubit.startCreate(supplierId: supplierId, productId: productId);
        }
        return cubit;
      },
      child: _ProgramFormView(isEdit: isEdit, programId: programId),
    );
  }
}

class _ProgramFormView extends StatefulWidget {
  final bool isEdit;
  final String? programId;

  const _ProgramFormView({required this.isEdit, this.programId});

  @override
  State<_ProgramFormView> createState() => _ProgramFormViewState();
}

class _ProgramFormViewState extends State<_ProgramFormView> {
  late final TextEditingController _nameController;
  late final TextEditingController _noteController;
  late final TextEditingController _buyQtyController;
  late final TextEditingController _freeQtyController;
  late final TextEditingController _targetQtyController;
  late final TextEditingController _rebatePctController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _noteController = TextEditingController();
    _buyQtyController = TextEditingController();
    _freeQtyController = TextEditingController();
    _targetQtyController = TextEditingController();
    _rebatePctController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    _buyQtyController.dispose();
    _freeQtyController.dispose();
    _targetQtyController.dispose();
    _rebatePctController.dispose();
    super.dispose();
  }

  void _syncControllers(ProgramFormDraft draft) {
    if (_nameController.text != draft.name) {
      _nameController.text = draft.name;
    }
    if (_noteController.text != draft.note) {
      _noteController.text = draft.note;
    }
    if (_buyQtyController.text != draft.buyQty) {
      _buyQtyController.text = draft.buyQty;
    }
    if (_freeQtyController.text != draft.freeQty) {
      _freeQtyController.text = draft.freeQty;
    }
    if (_targetQtyController.text != draft.targetQty) {
      _targetQtyController.text = draft.targetQty;
    }
    if (_rebatePctController.text != draft.rebatePercent) {
      _rebatePctController.text = draft.rebatePercent;
    }
  }

  void _leave(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go('/warehouse/costing');
    }
  }

  void _showSuccessToast(BuildContext context, String message, bool wide) {
    if (wide) {
      showInventoryTopToast(context, message: message);
    } else {
      VToast.show(
        context,
        title: message,
        message: '',
        type: VToastType.success,
      );
    }
  }

  Future<void> _retry(BuildContext context) async {
    final cubit = context.read<ProgramFormCubit>();
    if (widget.programId != null) {
      await cubit.startEdit(widget.programId!);
    } else {
      await cubit.startCreate();
    }
  }

  Future<void> _pickSupplierSheet(
    BuildContext context,
    ProgramFormState state,
  ) async {
    final cubit = context.read<ProgramFormCubit>();
    final suppliers = state.options?.suppliers ?? const [];
    final picked = await showProgramFilterSheet(
      context: context,
      title: 'Nhà cung cấp',
      items: [
        for (final s in suppliers)
          ProgramFilterItem(id: s.partnerId, label: s.displayName),
      ],
      selectedId: state.draft.supplierId,
    );
    if (picked == null || !context.mounted) return;
    cubit.update(
      (d) => d.copyWith(
        supplierId: picked.isEmpty ? null : picked,
        clearSupplier: picked.isEmpty,
      ),
    );
  }

  Future<void> _pickProductsSheet(
    BuildContext context,
    ProgramFormState state,
  ) async {
    final cubit = context.read<ProgramFormCubit>();
    final products = state.options?.products ?? const [];
    final picked = await showProgramProductPickerSheet(
      context: context,
      products: products,
      selectedIds: state.draft.productIds,
      allowMultiple: state.draft.kind != ProgramKind.buyXGetY,
    );
    if (picked == null || !context.mounted) return;
    cubit.update((d) => d.copyWith(productIds: picked));
  }

  Future<void> _pickDate(BuildContext context, ProgramFormState state) async {
    final cubit = context.read<ProgramFormCubit>();
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: state.draft.startedOn,
      firstDate: now.subtract(const Duration(days: 365 * 5)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null || !context.mounted) return;
    cubit.update((d) => d.copyWith(startedOn: picked));
  }

  Future<void> _endProgram(
    BuildContext context,
    ProgramFormState state,
    bool wide,
  ) async {
    final detail = state.editingDetail;
    if (detail == null) return;
    final confirmed = wide
        ? await showProgramEndDialog(context, programName: detail.row.name)
        : await showProgramEndSheet(context, programName: detail.row.name);
    if (!confirmed || !context.mounted) return;

    final cubit = context.read<ProgramFormCubit>();
    final ok = await cubit.end();
    if (!context.mounted) return;
    if (ok) {
      _showSuccessToast(context, 'Đã kết thúc chương trình', wide);
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop(true);
      } else {
        context.go('/warehouse/supplier-programs/${detail.row.id}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = warehouseUsesWebLayout(MediaQuery.sizeOf(context));
    final cubit = context.watch<ProgramFormCubit>();
    final state = cubit.state;
    _syncControllers(state.draft);

    void updateTier(int i, String q, String p) {
      cubit.update((d) {
        final next = List<({String minQty, String percent})>.from(d.tiers);
        next[i] = (minQty: q, percent: p);
        return d.copyWith(tiers: next);
      });
    }

    void addTier() {
      cubit.update((d) {
        if (d.tiers.length >= 5) return d;
        return d.copyWith(
          tiers: [...d.tiers, (minQty: '', percent: '')],
        );
      });
    }

    void removeTier(int i) {
      cubit.update((d) {
        if (d.tiers.length <= 1) return d;
        final next = List<({String minQty, String percent})>.from(d.tiers)
          ..removeAt(i);
        return d.copyWith(tiers: next);
      });
    }

    void changeKind(ProgramKind k) {
      cubit.update((d) {
        var ids = d.productIds;
        if (k == ProgramKind.buyXGetY && ids.length > 1) {
          ids = [ids.first];
        }
        return d.copyWith(kind: k, productIds: ids);
      });
    }

    return BlocListener<ProgramFormCubit, ProgramFormState>(
      listenWhen: (prev, curr) =>
          prev.savedProgramId != curr.savedProgramId &&
          curr.savedProgramId != null,
      listener: (context, s) {
        final id = s.savedProgramId;
        if (id == null) return;
        _showSuccessToast(context, 'Đã lưu chương trình', wide);
        if (widget.isEdit && Navigator.of(context).canPop()) {
          Navigator.of(context).pop(true);
        } else {
          context.pushReplacement('/warehouse/supplier-programs/$id');
        }
      },
      child: wide
          ? ProgramFormWide(
              state: state,
              isEdit: widget.isEdit,
              nameController: _nameController,
              noteController: _noteController,
              buyQtyController: _buyQtyController,
              freeQtyController: _freeQtyController,
              targetQtyController: _targetQtyController,
              rebatePctController: _rebatePctController,
              onCrumb: () => _leave(context),
              onCancel: () => _leave(context),
              onSave: cubit.submit,
              onRetry: () => _retry(context),
              onSupplierChanged: (id) => cubit.update(
                (d) => d.copyWith(
                  supplierId: id,
                  clearSupplier: id == null || id.isEmpty,
                ),
              ),
              onViewOverlapProgram: (id) =>
                  context.push('/warehouse/supplier-programs/$id'),
              onKindChanged: changeKind,
              onNameChanged: (v) => cubit.update((d) => d.copyWith(name: v)),
              onProductsChanged: (ids) =>
                  cubit.update((d) => d.copyWith(productIds: ids)),
              onTierChanged: updateTier,
              onAddTier: addTier,
              onRemoveTier: removeTier,
              onBuyQtyChanged: (v) =>
                  cubit.update((d) => d.copyWith(buyQty: v)),
              onFreeQtyChanged: (v) =>
                  cubit.update((d) => d.copyWith(freeQty: v)),
              onTargetQtyChanged: (v) =>
                  cubit.update((d) => d.copyWith(targetQty: v)),
              onRebatePctChanged: (v) =>
                  cubit.update((d) => d.copyWith(rebatePercent: v)),
              onPickDate: () => _pickDate(context, state),
              onNoteChanged: (v) => cubit.update((d) => d.copyWith(note: v)),
              onEndProgram: () => _endProgram(context, state, true),
            )
          : ProgramFormNarrow(
              state: state,
              isEdit: widget.isEdit,
              nameController: _nameController,
              noteController: _noteController,
              buyQtyController: _buyQtyController,
              freeQtyController: _freeQtyController,
              targetQtyController: _targetQtyController,
              rebatePctController: _rebatePctController,
              onBack: () => _leave(context),
              onSave: cubit.submit,
              onRetry: () => _retry(context),
              onPickSupplier: () => _pickSupplierSheet(context, state),
              onViewOverlapProgram: (id) =>
                  context.push('/warehouse/supplier-programs/$id'),
              onKindChanged: changeKind,
              onNameChanged: (v) => cubit.update((d) => d.copyWith(name: v)),
              onPickProducts: () => _pickProductsSheet(context, state),
              onRemoveProduct: (pid) => cubit.update(
                (d) => d.copyWith(
                  productIds:
                      d.productIds.where((id) => id != pid).toList(),
                ),
              ),
              onTierChanged: updateTier,
              onAddTier: addTier,
              onRemoveTier: removeTier,
              onBuyQtyChanged: (v) =>
                  cubit.update((d) => d.copyWith(buyQty: v)),
              onFreeQtyChanged: (v) =>
                  cubit.update((d) => d.copyWith(freeQty: v)),
              onTargetQtyChanged: (v) =>
                  cubit.update((d) => d.copyWith(targetQty: v)),
              onRebatePctChanged: (v) =>
                  cubit.update((d) => d.copyWith(rebatePercent: v)),
              onPickDate: () => _pickDate(context, state),
              onNoteChanged: (v) => cubit.update((d) => d.copyWith(note: v)),
              onEndProgram: () => _endProgram(context, state, false),
            ),
    );
  }
}
