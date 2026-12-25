import 'package:erp/core/config/wide_layout.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/pricing/data/customer_price_rule_repository.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/data/pricing_errors.dart';
import 'package:erp/features/pricing/logic/price_rule_customer_pick_cubit.dart';
import 'package:erp/features/pricing/presentation/pages/pricing_detail_page.dart';
import 'package:erp/features/pricing/logic/price_rule_form_view.dart';
import 'package:erp/features/pricing/logic/price_rule_pick_view.dart';
import 'package:erp/features/pricing/logic/price_rule_product_pick_cubit.dart';
import 'package:erp/features/pricing/presentation.dart';
import 'package:erp/features/pricing/presentation/routing/pricing_leave_guard.dart';
import 'package:erp/features/pricing/presentation/routing/pricing_subroute_page.dart';
import 'package:erp/features/pricing/presentation/widgets/form/price_rule_form_narrow.dart';
import 'package:erp/features/pricing/presentation/widgets/form/price_rule_form_prompts.dart';
import 'package:erp/features/pricing/presentation/widgets/form/price_rule_form_wide.dart';
import 'package:erp/features/pricing/presentation/widgets/form/price_rule_overwrite_dialog.dart';
import 'package:erp/features/pricing/presentation/widgets/pick/price_rule_pick_prompts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

/// PR-04 — Tạo / Sửa giá riêng (TH-04 US-02.1…02.8, T4-F3).
class PricingFormPage extends StatefulWidget {
  const PricingFormPage({
    super.key,
    this.ruleId,
    this.initialRule,
    this.returnCreatedToCaller = false,
  });

  final String? ruleId;
  final CustomerPriceRuleDetailDto? initialRule;
  final bool returnCreatedToCaller;

  @override
  State<PricingFormPage> createState() => _PricingFormPageState();
}

class _PricingFormPageState extends State<PricingFormPage> {
  late final PriceRuleFormCubit _cubit;
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final FocusNode _priceFocusNode = FocusNode();
  bool _leaving = false;
  bool _leaveDialogOpen = false;

  bool get _isEdit => widget.initialRule != null || widget.ruleId != null;

  @override
  void initState() {
    super.initState();
    final getIt = GetIt.instance;
    _cubit = PriceRuleFormCubit(
      ruleId: widget.ruleId,
      existingRule: widget.initialRule,
      mode: _isEdit ? PriceRuleFormMode.edit : PriceRuleFormMode.create,
      repository: getIt<CustomerPriceRuleRepository>(),
    );
    PricingLeaveGuard.register(_confirmLeave);
    _priceFocusNode.addListener(_onPriceFocusChanged);

    final initial = _cubit.state;
    if (initial is PriceRuleFormEditing && initial.seed > 0) {
      _syncControllers(initial);
    }
  }

  @override
  void dispose() {
    PricingLeaveGuard.unregister(_confirmLeave);
    _priceFocusNode.removeListener(_onPriceFocusChanged);
    _priceFocusNode.dispose();
    _priceController.dispose();
    _noteController.dispose();
    _cubit.close();
    super.dispose();
  }

  void _syncControllers(PriceRuleFormEditing form) {
    final priceText = form.rulePriceMinor != null
        ? dottedAmount(form.rulePriceMinor!)
        : '';
    _priceController.value = TextEditingValue(
      text: priceText,
      selection: TextSelection.collapsed(offset: priceText.length),
    );
    final noteText = form.note ?? '';
    _noteController.value = TextEditingValue(
      text: noteText,
      selection: TextSelection.collapsed(offset: noteText.length),
    );
  }

  /// Web: banner dưới giá sàn chỉ hiện khi rời ô giá (nhập xong).
  void _onPriceFocusChanged() {
    if (mounted) setState(() {});
  }

  void _onPriceChanged(int? amountDong) {
    _cubit.updatePrice(amountDong);
  }

  void _closeWithoutAsking() {
    _leaving = true;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/pricing');
    }
  }

  void _onSuccess(BuildContext context, CustomerPriceRuleDetailDto rule) {
    // T4-F5 Review 1 (sửa kèm Q25): form không tự báo toast — messenger gốc nằm
    // dưới route chi tiết nên toast không thấy được. Trang chi tiết báo: khi
    // nhận `pop(rule)` (`_openEdit`) hoặc qua `extra: PricingDetailArrival`.
    // Danh sách nhận `pop(rule)` khi tạo rồi mở chi tiết với `created`.
    _leaving = true;
    final arrival = _isEdit
        ? PricingDetailArrival.updated
        : PricingDetailArrival.created;
    if (_isEdit) {
      if (context.canPop()) {
        context.pop(rule);
      } else {
        context.go('/pricing/${rule.id}', extra: arrival);
      }
    } else if (widget.returnCreatedToCaller && context.canPop()) {
      context.pop(rule);
    } else {
      context.go('/pricing/${rule.id}', extra: arrival);
    }
  }

  Future<bool> _confirmLeave() async {
    if (_leaving) return true;
    final state = _cubit.state;
    if (state is! PriceRuleFormEditing) return true;
    if (state.isSubmitting) return false;
    if (!state.isDirty) return true;
    if (_leaveDialogOpen) return false;
    _leaveDialogOpen = true;
    final leave = await confirmPriceRuleLeave(context);
    _leaveDialogOpen = false;
    if (!mounted) return false;
    if (leave) {
      _leaving = true;
      return true;
    }
    return false;
  }

  Future<void> _requestLeave() async {
    final ok = await _confirmLeave();
    if (!ok || !mounted) return;
    _leaving = true;
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go('/pricing');
    }
  }

  Future<void> _onSave(BuildContext context, PriceRuleFormEditing form) async {
    String? changeReason;
    final rule = _cubit.existingRule;
    if (_isEdit && rule != null && form.rulePriceMinor != null) {
      final isDateChanged = priceRuleDatesChanged(
        fromA: form.effectiveFrom,
        toA: form.effectiveTo,
        fromB: rule.effectivePeriod.effectiveFrom,
        toB: rule.effectivePeriod.effectiveTo,
      );
      final result = await confirmPriceRuleSave(
        context,
        oldPriceLabel: MoneyFormatter.formatMinor(rule.price.amountMinor),
        newPriceLabel: MoneyFormatter.formatMinor(form.rulePriceMinor!),
        oldFromLabel: _formatDate(rule.effectivePeriod.effectiveFrom),
        newFromLabel: _formatDate(form.effectiveFrom),
        oldToLabel: _formatDate(rule.effectivePeriod.effectiveTo),
        newToLabel: _formatDate(form.effectiveTo),
        showOverwriteWarning: isDateChanged,
      );
      if (result == null || !result.confirmed || !mounted) return;
      changeReason = result.changeReason;
      if (isDateChanged) {
        await _cubit.confirmOverwrite(changeReason: changeReason);
        return;
      }
    }
    await _cubit.submit(changeReason: changeReason);
  }

  String _formatDate(DateTime? date) =>
      date == null ? 'Không giới hạn' : VDateTime.date(date);

  static DateTime _calendarUtc(DateTime value) =>
      DateTime.utc(value.year, value.month, value.day);

  Future<void> _pickCustomer() async {
    final current = _cubit.state;
    final selectedId = current is PriceRuleFormEditing
        ? current.customerId
        : null;
    final partnerRepo = GetIt.instance<PartnerRepository>();
    final partner = await pickPriceRuleCustomer(
      context,
      selectedId: selectedId,
      createCubit: () =>
          PriceRuleCustomerPickCubit(repository: partnerRepo)..load(),
    );
    if (partner != null && mounted) {
      _cubit.selectCustomer(
        customerId: partner.partnerId,
        customerName: partner.displayName,
        customerRoleLabel: priceRuleCustomerRoleLabel(partner.roles),
      );
    }
  }

  Future<void> _pickProductOnly() async {
    final current = _cubit.state;
    final selectedId = current is PriceRuleFormEditing
        ? current.productId
        : null;
    final pricingRepo = GetIt.instance<CustomerPriceRuleRepository>();
    final product = await pickPriceRuleProduct(
      context,
      selectedId: selectedId,
      createCubit: () =>
          PriceRuleProductPickCubit(repository: pricingRepo)..load(),
    );
    if (product != null && mounted) {
      _cubit.selectProduct(product);
    }
  }

  Future<void> _pickUnitOnly(PriceRuleFormEditing form) async {
    final prodId = form.productId;
    final prodName = form.productName;
    if (prodId == null || prodName == null) return;
    final pricingRepo = GetIt.instance<CustomerPriceRuleRepository>();
    final unit = await pickPriceRuleUnit(
      context,
      productName: prodName,
      selectedId: form.productUnitId,
      createCubit: () => PriceRuleProductPickCubit(
        repository: pricingRepo,
        productId: prodId,
      )..load(),
    );
    if (unit != null && mounted) {
      _cubit.selectProductUnit(unit);
    }
  }

  /// T4-F4 Q12: iPhone ô gộp "Sản phẩm & đơn vị" mở sheet gộp.
  Future<void> _pickProductAndUnit() async {
    final current = _cubit.state;
    final selectedUnitId = current is PriceRuleFormEditing
        ? current.productUnitId
        : null;
    final pricingRepo = GetIt.instance<CustomerPriceRuleRepository>();
    final picked = await pickPriceRuleProductUnit(
      context,
      selectedUnitId: selectedUnitId,
      createCubit: () =>
          PriceRuleProductPickCubit(repository: pricingRepo)..load(),
    );
    if (picked != null && mounted) {
      _cubit.selectProductAndUnit(picked.product, picked.unit);
    }
  }

  /// Q27: Sửa cho phép firstDate = min(today, mốc effectiveFrom).
  Future<void> _pickEffectiveFrom(PriceRuleFormEditing form) async {
    final today = _calendarUtc(priceRuleToday());
    final baseline = _cubit.existingRule?.effectivePeriod.effectiveFrom;
    final firstDate = (_isEdit && baseline != null && baseline.isBefore(today))
        ? _calendarUtc(baseline)
        : today;
    final current = form.effectiveFrom != null
        ? _calendarUtc(form.effectiveFrom!)
        : today;
    final initialDate = current.isBefore(firstDate) ? firstDate : current;
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      _cubit.updateDates(effectiveFrom: _calendarUtc(picked));
    }
  }

  Future<void> _pickEffectiveTo(PriceRuleFormEditing form) async {
    final today = _calendarUtc(priceRuleToday());
    final from = form.effectiveFrom == null
        ? today
        : _calendarUtc(form.effectiveFrom!);
    final minDate = from.isBefore(today) ? today : from;
    final picked = await pickPriceRuleEffectiveTo(
      context,
      current: form.effectiveTo,
      minDate: minDate,
    );
    if (picked == null || !mounted) return;
    if (picked.unlimited) {
      _cubit.clearEffectiveTo();
    } else if (picked.date != null) {
      _cubit.updateDates(effectiveTo: _calendarUtc(picked.date!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDialog = PricingSubrouteScope.maybeOf(context)?.isDialog ?? false;
    final title = _isEdit ? 'Sửa giá riêng' : 'Tạo giá riêng';

    return BlocProvider.value(
      value: _cubit,
      child: MultiBlocListener(
        listeners: [
          BlocListener<PriceRuleFormCubit, PriceRuleFormState>(
            listenWhen: (prev, cur) =>
                cur is PriceRuleFormEditing &&
                (prev is! PriceRuleFormEditing || prev.seed != cur.seed),
            listener: (context, state) {
              if (state is PriceRuleFormEditing) {
                _syncControllers(state);
              }
            },
          ),
          BlocListener<PriceRuleFormCubit, PriceRuleFormState>(
            listener: (context, state) async {
              if (state is PriceRuleFormSuccess) {
                _onSuccess(context, state.rule);
              } else if (state is PriceRuleFormError) {
                if (state.code == PricingErrorCodes.duplicateActiveRule) {
                  final editing =
                      _cubit.lastEditing ?? const PriceRuleFormEditing();
                  final confirmed = await confirmPriceRuleOverwrite(
                    context,
                    summary: PriceRuleOverwriteSummary(
                      customerName: editing.customerName ?? '—',
                      productName: editing.productName ?? '—',
                      unitName: editing.productUnitName ?? '—',
                      conflict: editing.conflict,
                      newPriceMinor: editing.rulePriceMinor ?? 0,
                      currencyCode: editing.currencyCode,
                      newFrom: editing.effectiveFrom ?? _calendarUtc(priceRuleToday()),
                      newTo: editing.effectiveTo,
                      mode: editing.mode,
                    ),
                  );
                  if (confirmed && context.mounted) {
                    await _cubit.confirmOverwrite();
                  }
                } else {
                  VToast.show(
                    context,
                    title: 'Lỗi',
                    message: _mapErrorToMessage(state.code),
                    type: VToastType.danger,
                  );
                }
              }
            },
          ),
        ],
        child: BlocBuilder<PriceRuleFormCubit, PriceRuleFormState>(
          builder: (context, state) {
            if (state is PriceRuleFormLoading ||
                state is PriceRuleFormInitial) {
              return _buildLoadingScaffold(title: title, isDialog: isDialog);
            }

            if (state is PriceRuleFormLoadFailed) {
              return _buildLoadFailedScaffold(
                title: title,
                code: state.code,
                isDialog: isDialog,
              );
            }

            if (state is PriceRuleFormNoPermission) {
              if (isDialog) {
                return PriceRuleFormBlockedWide(
                  title: title,
                  icon: VIcons.lock,
                  heading: _isEdit
                      ? 'Bạn không có quyền sửa giá riêng'
                      : 'Bạn không có quyền tạo giá riêng',
                  description: _isEdit
                      ? 'Liên hệ quản trị viên nếu bạn cần quyền chỉnh sửa giá riêng.'
                      : 'Liên hệ quản trị viên nếu bạn cần quyền tạo giá riêng.',
                  onClose: _closeWithoutAsking,
                  actions: [
                    VButton(
                      label: 'Đóng',
                      variant: VButtonVariant.primary,
                      onPressed: _closeWithoutAsking,
                    ),
                  ],
                );
              }
              return VPageScaffold(
                title: title,
                showBackButton: true,
                body: PriceRuleFormNoPermissionState(
                  isEdit: _isEdit,
                  onClose: _closeWithoutAsking,
                ),
              );
            }

            final form = state is PriceRuleFormEditing
                ? state
                : const PriceRuleFormEditing();
            final canPop = _leaving || (!form.isDirty && !form.isSubmitting);

            final rootKey = Key(
              _isEdit ? 'wgt_e02_u06_fr01_01' : 'wgt_e02_u04_fr01_01',
            );

            if (!isDialog) {
              return PopScope<Object?>(
                canPop: canPop,
                onPopInvokedWithResult: (didPop, _) {
                  FocusManager.instance.primaryFocus?.unfocus();
                  if (!didPop) _requestLeave();
                },
                child: Scaffold(
                  key: rootKey,
                  backgroundColor: context.vColors.background,
                  resizeToAvoidBottomInset: false,
                  body: PriceRuleFormNarrow(
                    form: form,
                    priceController: _priceController,
                    noteController: _noteController,
                    onBack: _requestLeave,
                    onCancel: _requestLeave,
                    onSave: () => _onSave(context, form),
                    onPickCustomer: _pickCustomer,
                    onPickProductUnit: _pickProductAndUnit,
                    onPickFrom: () => _pickEffectiveFrom(form),
                    onPickTo: () => _pickEffectiveTo(form),
                    onReload: _cubit.reloadExistingRule,
                    onViewConflict: (ruleId) =>
                        context.push('/pricing/$ruleId'),
                    onPriceChanged: _onPriceChanged,
                    onNoteChanged: _cubit.updateNote,
                  ),
                ),
              );
            }

            return PopScope<Object?>(
              canPop: canPop,
              onPopInvokedWithResult: (didPop, _) {
                FocusManager.instance.primaryFocus?.unfocus();
                if (!didPop) _requestLeave();
              },
              child: KeyedSubtree(
                key: rootKey,
                child: PriceRuleFormWide(
                  form: form,
                  priceController: _priceController,
                  priceFocusNode: _priceFocusNode,
                  isPriceEditing: _priceFocusNode.hasFocus,
                  noteController: _noteController,
                  onClose: _requestLeave,
                  onCancel: _requestLeave,
                  onSave: () => _onSave(context, form),
                  onPickCustomer: _pickCustomer,
                  onPickProduct: _pickProductOnly,
                  onPickUnit: () => _pickUnitOnly(form),
                  onPickFrom: () => _pickEffectiveFrom(form),
                  onPickTo: () => _pickEffectiveTo(form),
                  onReload: _cubit.reloadExistingRule,
                  onViewConflict: (ruleId) => context.push('/pricing/$ruleId'),
                  onPriceChanged: _onPriceChanged,
                  onNoteChanged: _cubit.updateNote,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoadingScaffold({
    required String title,
    required bool isDialog,
  }) {
    if (isDialog) {
      return PriceRuleFormSkeletonWide(
        title: title,
        onClose: _closeWithoutAsking,
      );
    }
    return VPageScaffold(
      key: const Key('price_rule_form_skeleton'),
      title: title,
      showBackButton: false,
      leading: hidesBackButton(context) ? null : VIconBox(
        key: const Key('btn_price_rule_form_back'),
        icon: VIcons.arrowBack,
        semanticLabel: 'Quay lại',
        size: 40,
        backgroundColor: Colors.transparent,
        onTap: _closeWithoutAsking,
      ),
      body: Padding(
        padding: const EdgeInsets.all(VSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: const [
            VSkeleton(height: 56, borderRadius: VRadius.card),
            SizedBox(height: 12),
            VSkeleton(height: 120, borderRadius: VRadius.card),
            SizedBox(height: 12),
            VSkeleton(height: 60, borderRadius: VRadius.card),
            SizedBox(height: 12),
            VSkeleton(height: 72, borderRadius: VRadius.card),
          ],
        ),
      ),
      bottomBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(VSpacing.space4),
          child: Row(
            children: [
              Expanded(
                child: VButton(
                  key: const Key('btn_price_rule_form_cancel'),
                  label: 'Hủy',
                  variant: VButtonVariant.secondary,
                  fullWidth: true,
                  onPressed: _closeWithoutAsking,
                ),
              ),
              const VGap.horizontalMd(),
              const Expanded(
                child: VButton(
                  key: Key('btn_price_rule_form_save'),
                  label: 'Lưu',
                  variant: VButtonVariant.primary,
                  fullWidth: true,
                  onPressed: null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadFailedScaffold({
    required String title,
    required String code,
    required bool isDialog,
  }) {
    final isNotFound = code == PricingErrorCodes.notFound;
    if (isDialog) {
      return PriceRuleFormBlockedWide(
        title: title,
        icon: isNotFound ? VIcons.search : VIcons.warning,
        heading: isNotFound
            ? 'Không tìm thấy giá riêng'
            : 'Không tải được giá riêng.',
        description: isNotFound
            ? 'Giá riêng này không còn tồn tại hoặc đã bị xóa.'
            : 'Vui lòng thử lại sau.',
        onClose: _closeWithoutAsking,
        actions: isNotFound
            ? [
                VButton(
                  label: 'Đóng',
                  variant: VButtonVariant.primary,
                  onPressed: _closeWithoutAsking,
                ),
              ]
            : [
                VButton(
                  label: 'Đóng',
                  variant: VButtonVariant.secondary,
                  onPressed: _closeWithoutAsking,
                ),
                VButton(
                  label: 'Thử lại',
                  variant: VButtonVariant.primary,
                  onPressed: _cubit.retryLoad,
                ),
              ],
      );
    }
    return VPageScaffold(
      title: title,
      showBackButton: false,
      leading: hidesBackButton(context) ? null : VIconBox(
        key: const Key('btn_price_rule_form_back'),
        icon: VIcons.arrowBack,
        semanticLabel: 'Quay lại',
        size: 40,
        backgroundColor: Colors.transparent,
        onTap: _closeWithoutAsking,
      ),
      body: Center(
        child: VEmptyState(
          tone: VComponentTone.primary,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              VEmptyHeader(
                children: [
                  VEmptyMedia(
                    icon: isNotFound ? VIcons.search : VIcons.warning,
                  ),
                  VEmptyTitle(
                    isNotFound
                        ? 'Không tìm thấy giá riêng'
                        : 'Không tải được giá riêng.',
                  ),
                  VEmptyDescription(
                    isNotFound
                        ? 'Giá riêng này không còn tồn tại hoặc đã bị xóa.'
                        : 'Vui lòng thử lại sau.',
                  ),
                ],
              ),
              const SizedBox(height: VSpacing.space6),
              if (isNotFound)
                VButton(
                  label: 'Đóng',
                  variant: VButtonVariant.primary,
                  onPressed: _closeWithoutAsking,
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    VButton(
                      label: 'Đóng',
                      variant: VButtonVariant.secondary,
                      onPressed: _closeWithoutAsking,
                    ),
                    const VGap.horizontalSm(),
                    VButton(
                      label: 'Thử lại',
                      variant: VButtonVariant.primary,
                      onPressed: _cubit.retryLoad,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _mapErrorToMessage(String code) => switch (code) {
    PricingErrorCodes.duplicateActiveRule =>
      'Đã tồn tại giá riêng đang hoạt động trùng thời gian. '
          'Vui lòng điều chỉnh khoảng hiệu lực hoặc chọn đối tượng khác.',
    PricingErrorCodes.belowFloorBlocked => 'Giá nhập thấp hơn giá sàn quy định.',
    PricingErrorCodes.referenceInvalid =>
      'Khách hàng hoặc sản phẩm không hợp lệ.',
    PricingErrorCodes.noPermission => 'Bạn không có quyền thực hiện.',
    PricingErrorCodes.stateChanged => 'Dữ liệu đã thay đổi. Vui lòng tải lại.',
    PricingErrorCodes.validationError => 'Thông tin nhập không hợp lệ.',
    PricingErrorCodes.systemError =>
      'Không thể lưu giá riêng. Vui lòng thử lại.',
    _ => 'Không thể lưu giá riêng. Vui lòng thử lại.',
  };
}
