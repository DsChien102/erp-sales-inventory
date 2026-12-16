import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_detail_state.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_form_state.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_list_state.dart';
import 'package:erp/features/inventory/logic/supplier_program/supplier_program_rules.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/projected_cost_state.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_detail_narrow.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_detail_wide.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_end_sheet.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_filter_sheet.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_form_narrow.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_form_wide.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_list_narrow.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_list_wide.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_product_picker_sheet.dart';
import 'package:erp/features/inventory/presentation/supplier_program/widgets/program_end_dialog.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/projected_cost_narrow.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/projected_cost_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_test_surface.dart';
import '../../support/t7f6_samples.dart';
import '../../support/t7f8_samples.dart';
import '../../support/t7f8_test_fonts.dart';
import '../../support/t7f9_samples.dart';

const _phone = Size(390, 844);
const _web = Size(1280, 800);
const _web1024 = Size(1024, 800);

void _noop() {}

void main() {
  setUpAll(() async {
    await loadT7F8Fonts();
  });

  Future<void> pumpBox(
    WidgetTester tester,
    Size size,
    Widget child, {
    Future<void> Function(BuildContext context)? afterBuild,
  }) async {
    useInventoryTestSurface(size);
    // Bóng thật (như t7f2…t7f5): mặc định flutter_test vẽ BoxShadow thành dải
    // phẳng (R10). Trả lại `true` trong `snap` trước khi test kết thúc.
    debugDisableShadows = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: Builder(
          builder: (ctx) {
            if (afterBuild != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                unawaited(afterBuild(ctx));
              });
            }
            return child;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> snap(WidgetTester tester, String name) async {
    try {
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/t7f9/flutter-$name.png'),
      );
    } finally {
      debugDisableShadows = true;
    }
  }

  ProgramListState listState({
    ProgramListStatus status = ProgramListStatus.ready,
    ProgramStatus? statusFilter,
    String? supplierId,
    String? productId,
  }) {
    return ProgramListState(
      status: status,
      all: status == ProgramListStatus.empty ||
              status == ProgramListStatus.loadError
          ? const []
          : t7f9Programs(),
      options: kT7F9Options,
      statusFilter: statusFilter,
      supplierId: supplierId,
      productId: productId,
    );
  }

  Widget listWide(ProgramListState s, {String? open}) => ProgramListWide(
        state: s,
        onCrumb: _noop,
        onCreate: _noop,
        onRetry: _noop,
        onQueryChanged: (_) {},
        onSupplierChanged: (_) {},
        onProductChanged: (_) {},
        onStatusChanged: (_) {},
        onClearFilters: _noop,
        onOpenDetail: (_) {},
        onOpenRebate: (_) {},
        initialOpenDropdown: open,
      );

  Widget listNarrow(ProgramListState s) => ProgramListNarrow(
        state: s,
        onBack: _noop,
        onSwitchToCost: _noop,
        onCreate: _noop,
        onRetry: _noop,
        onQueryChanged: (_) {},
        onOpenSupplierFilter: _noop,
        onOpenProductFilter: _noop,
        onClearSupplier: _noop,
        onClearProduct: _noop,
        onClearFilters: _noop,
        onStatusChanged: (_) {},
        onOpenDetail: (_) {},
      );

  ProgramFormState formState(String ca) {
    if (ca == 'loading') {
      return ProgramFormState(
        status: ProgramFormStatus.loading,
        draft: t7f9FormDraft('new'),
      );
    }
    if (ca == 'error') {
      return ProgramFormState(
        status: ProgramFormStatus.loadError,
        draft: t7f9FormDraft('new'),
        isEdit: false,
      );
    }
    if (ca == 'locked' || ca == 'end-sheet') {
      final d = t7f9Detail(kT7F8ProgPnBxgy);
      return ProgramFormState(
        status: ProgramFormStatus.locked,
        draft: t7f9FormDraft('edit'),
        options: kT7F9Options,
        editingDetail: d,
        isEdit: true,
      );
    }
    final key = ca == 'product-sheet' ? 'rebate' : ca;
    final draft = t7f9FormDraft(key);
    final isEdit = ca == 'edit';
    final submitted = ca == 'errors' || ca == 'mixed-uom';
    return ProgramFormState(
      status: ProgramFormStatus.editing,
      draft: draft,
      options: kT7F9Options,
      editingDetail: isEdit ? t7f9Detail(kT7F8ProgMdTier) : null,
      isEdit: isEdit,
      showErrors: submitted,
      errors: submitted ? validateProgramForm(draft, kT7F9Products) : const {},
    );
  }

  Widget formWide(ProgramFormState s, {String? open}) => ProgramFormWide(
        state: s,
        isEdit: s.isEdit,
        nameController: TextEditingController(text: s.draft.name),
        noteController: TextEditingController(text: s.draft.note),
        buyQtyController: TextEditingController(text: s.draft.buyQty),
        freeQtyController: TextEditingController(text: s.draft.freeQty),
        targetQtyController: TextEditingController(text: s.draft.targetQty),
        rebatePctController: TextEditingController(text: s.draft.rebatePercent),
        onCrumb: _noop,
        onCancel: _noop,
        onSave: _noop,
        onRetry: _noop,
        onSupplierChanged: (_) {},
        onViewOverlapProgram: (_) {},
        onKindChanged: (_) {},
        onNameChanged: (_) {},
        onProductsChanged: (_) {},
        onTierChanged: (_, _, _) {},
        onAddTier: _noop,
        onRemoveTier: (_) {},
        onBuyQtyChanged: (_) {},
        onFreeQtyChanged: (_) {},
        onTargetQtyChanged: (_) {},
        onRebatePctChanged: (_) {},
        onPickDate: _noop,
        onNoteChanged: (_) {},
        onEndProgram: _noop,
        initialOpenMenu: open,
      );

  Widget formNarrow(ProgramFormState s) => ProgramFormNarrow(
        state: s,
        isEdit: s.isEdit,
        nameController: TextEditingController(text: s.draft.name),
        noteController: TextEditingController(text: s.draft.note),
        buyQtyController: TextEditingController(text: s.draft.buyQty),
        freeQtyController: TextEditingController(text: s.draft.freeQty),
        targetQtyController: TextEditingController(text: s.draft.targetQty),
        rebatePctController: TextEditingController(text: s.draft.rebatePercent),
        onBack: _noop,
        onSave: _noop,
        onRetry: _noop,
        onPickSupplier: _noop,
        onViewOverlapProgram: (_) {},
        onKindChanged: (_) {},
        onNameChanged: (_) {},
        onPickProducts: _noop,
        onRemoveProduct: (_) {},
        onTierChanged: (_, _, _) {},
        onAddTier: _noop,
        onRemoveTier: (_) {},
        onBuyQtyChanged: (_) {},
        onFreeQtyChanged: (_) {},
        onTargetQtyChanged: (_) {},
        onRebatePctChanged: (_) {},
        onPickDate: _noop,
        onNoteChanged: (_) {},
        onEndProgram: _noop,
      );

  ProgramDetailState detailState(String ca) {
    if (ca == 'loading') {
      return const ProgramDetailState(status: ProgramDetailStatus.loading);
    }
    if (ca == 'not-found') {
      return const ProgramDetailState(status: ProgramDetailStatus.notFound);
    }
    if (ca == 'error') {
      return const ProgramDetailState(status: ProgramDetailStatus.loadError);
    }
    final id = switch (ca) {
      'reached' => kT7F8ProgAvRebate,
      'tier' || 'end-sheet' || 'end-error' => kT7F8ProgMdTier,
      'bxgy' => kT7F8ProgPnBxgy,
      'recorded' => kT7F8ProgPnRebateQ3,
      'ended' => kT7F8ProgAvTierOld,
      _ => kT7F8ProgRcvRebate,
    };
    return ProgramDetailState(
      status: ProgramDetailStatus.ready,
      data: t7f9Detail(id),
      actionError: ca == 'end-error'
          ? 'Không kết thúc được chương trình. Thử lại.'
          : null,
    );
  }

  Widget? projectedFor(String ca, bool wide) {
    if (ca != 'active-rebate' && ca != 'projected-short') return null;
    final extra = ca == 'projected-short' ? 40 : 60;
    final pState = ProjectedCostState(
      productId: kT7F6ProdRoyalCanin,
      extraText: '$extra',
      priceText: '342.000',
      result: t7f9ProjectedRoyalCanin(extraQty: extra),
      loading: false,
    );
    final products = t7f9Detail(kT7F8ProgRcvRebate).products;
    final extraCtrl = TextEditingController(text: '$extra');
    final priceCtrl = TextEditingController(text: '342.000');
    if (wide) {
      return ProjectedCostWide(
        state: pState,
        products: products,
        extraController: extraCtrl,
        priceController: priceCtrl,
        onRetry: _noop,
        onSelectProduct: (_) {},
        onExtraChanged: (_) {},
        onPriceChanged: (_) {},
      );
    }
    return ProjectedCostNarrow(
      state: pState,
      products: products,
      extraController: extraCtrl,
      priceController: priceCtrl,
      onRetry: _noop,
      onSelectProduct: (_) {},
      onExtraChanged: (_) {},
      onPriceChanged: (_) {},
    );
  }

  Widget detailWide(String ca) => ProgramDetailWide(
        state: detailState(ca),
        onCrumb: _noop,
        onRetry: _noop,
        onBackToList: _noop,
        onEnd: _noop,
        onEdit: _noop,
        onRecordRebate: _noop,
        onOpenProduct: (_) {},
        projectedOverride: projectedFor(ca, true),
      );

  Widget detailNarrow(String ca) => ProgramDetailNarrow(
        state: detailState(ca),
        onBack: _noop,
        onRetry: _noop,
        onBackToList: _noop,
        onEnd: _noop,
        onEdit: _noop,
        onRecordRebate: _noop,
        onOpenSupplier: (_) {},
        onOpenProduct: (_) {},
        projectedOverride: projectedFor(ca, false),
      );

  // ==================== P1 programs__* ====================
  final p1Cases = [
    ('active', listState()),
    ('reached', listState(statusFilter: ProgramStatus.reached)),
    ('supplier-filter', listState(supplierId: kT7F8SupPn)),
    ('filter-empty', listState(supplierId: kT7F9SupVm)),
    ('empty', listState(status: ProgramListStatus.empty)),
    ('error', listState(status: ProgramListStatus.loadError)),
    ('loading', listState(status: ProgramListStatus.loading)),
  ];

  for (final (ca, s) in p1Cases) {
    testWidgets('programs__$ca-1280', (tester) async {
      await pumpBox(tester, _web, listWide(s));
      await snap(tester, 'programs__$ca-1280');
    });
    testWidgets('programs__$ca-390', (tester) async {
      await pumpBox(tester, _phone, listNarrow(s));
      await snap(tester, 'programs__$ca-390');
    });
  }

  testWidgets('programs__supplier-sheet-1280', (tester) async {
    await pumpBox(tester, _web, listWide(listState(), open: 'supplier'));
    await snap(tester, 'programs__supplier-sheet-1280');
  });

  testWidgets('programs__product-sheet-1280', (tester) async {
    await pumpBox(tester, _web, listWide(listState(), open: 'product'));
    await snap(tester, 'programs__product-sheet-1280');
  });

  testWidgets('programs__supplier-sheet-390', (tester) async {
    await pumpBox(
      tester,
      _phone,
      listNarrow(listState()),
      afterBuild: (ctx) => showProgramFilterSheet(
        context: ctx,
        title: 'Nhà cung cấp',
        items: [
          for (final s in kT7F9Suppliers)
            ProgramFilterItem(id: s.partnerId, label: s.displayName),
        ],
        selectedId: kT7F8SupPn,
      ),
    );
    await snap(tester, 'programs__supplier-sheet-390');
  });

  testWidgets('programs__product-sheet-390', (tester) async {
    await pumpBox(
      tester,
      _phone,
      listNarrow(listState()),
      afterBuild: (ctx) => showProgramFilterSheet(
        context: ctx,
        title: 'Sản phẩm',
        items: [
          for (final p in kT7F9Products)
            ProgramFilterItem(
              id: p.productId,
              label: p.name,
              subtitle: '${p.code} · ${p.baseUom}',
            ),
        ],
        selectedId: null,
      ),
    );
    await snap(tester, 'programs__product-sheet-390');
  });

  testWidgets('programs__active-1024', (tester) async {
    await pumpBox(tester, _web1024, listWide(listState()));
    await snap(tester, 'programs__active-1024');
  });

  // ==================== P2 program-form__* ====================
  const p2Cases = [
    'new',
    'from-compare',
    'tier',
    'bxgy',
    'rebate',
    'errors',
    'overlap',
    'mixed-uom',
    'edit',
    'locked',
    'loading',
    'error',
  ];

  for (final ca in p2Cases) {
    testWidgets('program-form__$ca-1280', (tester) async {
      await pumpBox(tester, _web, formWide(formState(ca)));
      await snap(tester, 'program-form__$ca-1280');
    });
    testWidgets('program-form__$ca-390', (tester) async {
      await pumpBox(tester, _phone, formNarrow(formState(ca)));
      await snap(tester, 'program-form__$ca-390');
    });
  }

  testWidgets('program-form__product-sheet-1280', (tester) async {
    await pumpBox(
      tester,
      _web,
      formWide(formState('rebate'), open: 'product'),
    );
    await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    await snap(tester, 'program-form__product-sheet-1280');
  });

  testWidgets('program-form__product-sheet-390', (tester) async {
    await pumpBox(
      tester,
      _phone,
      formNarrow(formState('rebate')),
      afterBuild: (ctx) => showProgramProductPickerSheet(
        context: ctx,
        products: kT7F9Products,
        selectedIds: const [kT7F6ProdNobivac, kT7F6ProdAmox],
        allowMultiple: true,
      ),
    );
    await snap(tester, 'program-form__product-sheet-390');
  });

  testWidgets('program-form__end-sheet-1280', (tester) async {
    await pumpBox(
      tester,
      _web,
      formWide(formState('locked')),
      afterBuild: (ctx) => showProgramEndDialog(
        ctx,
        programName: 'Mua 10 tặng 1 Frontline',
      ),
    );
    await snap(tester, 'program-form__end-sheet-1280');
  });

  testWidgets('program-form__end-sheet-390', (tester) async {
    await pumpBox(
      tester,
      _phone,
      formNarrow(formState('locked')),
      afterBuild: (ctx) => showProgramEndSheet(
        ctx,
        programName: 'Mua 10 tặng 1 Frontline',
      ),
    );
    await snap(tester, 'program-form__end-sheet-390');
  });

  // ==================== P3 program-detail__* ====================
  const p3Cases = [
    'active-rebate',
    'projected-short',
    'reached',
    'tier',
    'bxgy',
    'recorded',
    'ended',
    'end-error',
    'loading',
    'not-found',
    'error',
  ];

  for (final ca in p3Cases) {
    testWidgets('program-detail__$ca-1280', (tester) async {
      await pumpBox(tester, _web, detailWide(ca));
      await snap(tester, 'program-detail__$ca-1280');
    });
    testWidgets('program-detail__$ca-390', (tester) async {
      await pumpBox(tester, _phone, detailNarrow(ca));
      await snap(tester, 'program-detail__$ca-390');
    });
  }

  testWidgets('program-detail__end-sheet-1280', (tester) async {
    await pumpBox(
      tester,
      _web,
      detailWide('tier'),
      afterBuild: (ctx) => showProgramEndDialog(
        ctx,
        programName: 'Giảm theo bậc Amox · Minh Dũng',
      ),
    );
    await snap(tester, 'program-detail__end-sheet-1280');
  });

  testWidgets('program-detail__end-sheet-390', (tester) async {
    await pumpBox(
      tester,
      _phone,
      detailNarrow('tier'),
      afterBuild: (ctx) => showProgramEndSheet(
        ctx,
        programName: 'Giảm theo bậc Amox · Minh Dũng',
      ),
    );
    await snap(tester, 'program-detail__end-sheet-390');
  });

  testWidgets('program-detail__active-rebate-1024', (tester) async {
    await pumpBox(tester, _web1024, detailWide('active-rebate'));
    await snap(tester, 'program-detail__active-rebate-1024');
  });
}
