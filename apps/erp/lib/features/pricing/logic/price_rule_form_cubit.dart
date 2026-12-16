import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../data/customer_price_rule_repository.dart';
import '../data/mappers/customer_price_rule_json.dart';
import '../data/models.dart';
import '../data/pricing_errors.dart';
import 'price_rule_form_state.dart';
import 'price_rule_form_view.dart';

/// Cubit form tạo/sửa giá riêng (S1/S5 — SG-03, T4-F3 Q8).
final class PriceRuleFormCubit extends Cubit<PriceRuleFormState> {
  PriceRuleFormCubit({
    required CustomerPriceRuleRepository repository,
    PriceRuleFormMode mode = PriceRuleFormMode.create,
    String? ruleId,
    CustomerPriceRuleDetailDto? existingRule,
    DateTime Function()? today,
  }) : _repository = repository,
       _mode = mode,
       _ruleId = ruleId ?? existingRule?.id,
       _existingRule = existingRule,
       _today = today ?? priceRuleToday,
       super(const PriceRuleFormInitial()) {
    _init();
  }

  final CustomerPriceRuleRepository _repository;
  final PriceRuleFormMode _mode;
  final String? _ruleId;
  CustomerPriceRuleDetailDto? _existingRule;
  final DateTime Function() _today;

  DateTime? _createDefaultFrom;
  int _seed = 0;
  PriceRuleFormEditing? _lastEditing;

  // Idempotency key cho lần tạo mới.
  String? _idempotencyKey;

  CustomerPriceRuleDetailDto? get existingRule => _existingRule;
  PriceRuleFormEditing? get lastEditing => _lastEditing;

  @override
  void emit(PriceRuleFormState state) {
    if (state is PriceRuleFormEditing) {
      _lastEditing = state;
    }
    super.emit(state);
  }

  void _init() {
    if (_mode == PriceRuleFormMode.edit) {
      final rule = _existingRule;
      if (rule != null) {
        _seedFromRule(rule);
      } else if (_ruleId != null) {
        _loadById();
      } else {
        emit(const PriceRuleFormLoadFailed(code: PricingErrorCodes.notFound));
      }
    } else {
      final defaultFrom = _calendarUtc(_today());
      _createDefaultFrom = defaultFrom;
      emit(
        PriceRuleFormEditing(
          mode: PriceRuleFormMode.create,
          effectiveFrom: defaultFrom,
          isDirty: false,
        ),
      );
    }
  }

  Future<void> _loadById() async {
    final id = _ruleId;
    if (id == null) return;
    emit(const PriceRuleFormLoading());
    try {
      final detail = await _repository.getDetail(
        ruleId: id,
        businessDate: _calendarUtc(_today()),
      );
      if (isClosed) return;
      _existingRule = detail;
      _seedFromRule(detail);
    } on AppException catch (e) {
      if (isClosed) return;
      if (e.code == PricingErrorCodes.noPermission) {
        emit(const PriceRuleFormNoPermission());
      } else {
        emit(PriceRuleFormLoadFailed(code: e.code));
      }
    } catch (_) {
      if (isClosed) return;
      emit(const PriceRuleFormLoadFailed(code: PricingErrorCodes.systemError));
    }
  }

  Future<void> retryLoad() async {
    if (_mode != PriceRuleFormMode.edit || _ruleId == null) return;
    await _loadById();
  }

  void _seedFromRule(CustomerPriceRuleDetailDto rule) {
    if (!rule.availableActions.contains(
      CustomerPriceRuleAvailableActions.edit,
    )) {
      emit(const PriceRuleFormNoPermission());
      return;
    }
    _seed += 1;
    final outcome = rule.validationOutcome;
    emit(
      PriceRuleFormEditing(
        mode: PriceRuleFormMode.edit,
        seed: _seed,
        customerId: rule.customer.customerId,
        customerName: rule.customer.displayName,
        customerRoleLabel: rule.customer.status,
        productId: rule.productUnit.productId,
        productName: rule.productUnit.productName,
        productUnitId: rule.productUnit.productUnitId,
        productUnitName: rule.productUnit.unitName,
        rulePriceMinor: rule.price.amountMinor,
        currencyCode: rule.price.currencyCode,
        effectiveFrom: rule.effectivePeriod.effectiveFrom,
        effectiveTo: rule.effectivePeriod.effectiveTo,
        note: rule.note,
        listPriceMinor: outcome.listPrice?.amountMinor,
        floorPriceMinor: outcome.floorPrice?.amountMinor,
        floorPriceHidden: outcome.floorPriceHidden,
        hasStateChanged: false,
        isDirty: false,
        updatedByName: rule.updatedByName,
        updatedAt: rule.updatedAt,
      ),
    );
  }

  void selectCustomer({
    required String customerId,
    required String customerName,
    String? customerRoleLabel,
  }) {
    final current = _editingOrNew();
    final next = current.copyWith(
      customerId: customerId,
      customerName: customerName,
      customerRoleLabel: customerRoleLabel,
      hasStateChanged: false,
    );
    emit(next.copyWith(isDirty: _computeDirty(next)));
  }

  void selectProduct(PriceRuleProductOption product) {
    final current = _editingOrNew();
    if (current.productId == product.productId) {
      return;
    }
    final base = product.baseUnit;
    // Reset đơn vị khi đổi sản phẩm.
    final next = current.copyWith(
      productId: product.productId,
      productName: product.productName,
      productUnitId: null,
      productUnitName: null,
      currencyCode: product.currencyCode,
      listPriceMinor: base?.listPriceMinor,
      floorPriceMinor: base?.floorPriceMinor,
      floorPriceHidden: base?.floorPriceHidden ?? false,
      hasStateChanged: false,
    );
    emit(next.copyWith(isDirty: _computeDirty(next)));
  }

  void selectProductUnit(PriceRuleUnitOption unit) {
    final current = _editingOrNew();
    final next = current.copyWith(
      productUnitId: unit.productUnitId,
      productUnitName: unit.unitName,
      listPriceMinor: unit.listPriceMinor,
      floorPriceMinor: unit.floorPriceMinor,
      floorPriceHidden: unit.floorPriceHidden,
      hasStateChanged: false,
    );
    emit(next.copyWith(isDirty: _computeDirty(next)));
  }

  void selectProductAndUnit(
    PriceRuleProductOption product,
    PriceRuleUnitOption unit,
  ) {
    final current = _editingOrNew();
    final next = current.copyWith(
      productId: product.productId,
      productName: product.productName,
      productUnitId: unit.productUnitId,
      productUnitName: unit.unitName,
      currencyCode: product.currencyCode,
      listPriceMinor: unit.listPriceMinor,
      floorPriceMinor: unit.floorPriceMinor,
      floorPriceHidden: unit.floorPriceHidden,
      hasStateChanged: false,
    );
    emit(next.copyWith(isDirty: _computeDirty(next)));
  }

  void updatePrice(int? amountMinor) {
    final current = _editingOrNew();
    final next = current.copyWith(rulePriceMinor: amountMinor);
    emit(next.copyWith(isDirty: _computeDirty(next)));
  }

  void updateDates({DateTime? effectiveFrom, Object? effectiveTo = _sentinel}) {
    final current = _editingOrNew();
    final newFrom = effectiveFrom ?? current.effectiveFrom;
    final newTo = effectiveTo == _sentinel
        ? current.effectiveTo
        : effectiveTo as DateTime?;
    final next = current.copyWith(
      effectiveFrom: newFrom,
      effectiveTo: newTo,
    );
    emit(next.copyWith(isDirty: _computeDirty(next)));
  }

  void clearEffectiveTo() {
    final current = _editingOrNew();
    final next = current.copyWith(effectiveTo: null);
    emit(next.copyWith(isDirty: _computeDirty(next)));
  }

  void updateNote(String? note) {
    final current = _editingOrNew();
    final normalized = _normalizeNote(note);
    final next = current.copyWith(note: normalized);
    emit(next.copyWith(isDirty: _computeDirty(next)));
  }

  /// D-09 / F-07: Tải lại rule khi STATE_CHANGED.
  Future<void> reloadExistingRule() async {
    final ruleId = _existingRule?.id ?? _ruleId;
    if (ruleId == null || _mode != PriceRuleFormMode.edit) return;
    final currentEditing = state is PriceRuleFormEditing
        ? state as PriceRuleFormEditing
        : null;

    try {
      final detail = await _repository.getDetail(
        ruleId: ruleId,
        businessDate: _calendarUtc(_today()),
      );
      if (isClosed) return;
      _existingRule = detail;
      _seedFromRule(detail);
    } catch (_) {
      if (isClosed) return;
      emit(const PriceRuleFormError(code: PricingErrorCodes.systemError));
      if (currentEditing != null) {
        emit(currentEditing.copyWith(isSubmitting: false, hasStateChanged: true));
      }
    }
  }

  /// SG-03: Submit form. Tạo thủ công bị chặn nếu trùng active interval.
  Future<void> submit({String? changeReason}) async {
    final current = _editingOrNew();
    if (!current.isValid) return;

    emit(
      current.copyWith(
        isSubmitting: true,
        hasStateChanged: false,
      ),
    );

    try {
      if (_mode == PriceRuleFormMode.create) {
        await _createRule(current);
      } else {
        await _updateRule(current, changeReason: changeReason);
      }
    } on AppException catch (e) {
      if (isClosed) return;
      await _handleBlocked(e);
    } catch (_) {
      if (isClosed) return;
      final editing = _editingOrNew();
      emit(const PriceRuleFormError(code: PricingErrorCodes.systemError));
      emit(editing.copyWith(isSubmitting: false));
    }
  }

  Future<void> _handleBlocked(AppException e) async {
    final editing = _editingOrNew();
    if (e.code == PricingErrorCodes.stateChanged) {
      emit(
        editing.copyWith(
          isSubmitting: false,
          hasStateChanged: true,
        ),
      );
    } else if (e.code == PricingErrorCodes.noPermission) {
      // Q8e: NoPermission là trạng thái cuối — không phát lại Editing.
      emit(const PriceRuleFormNoPermission());
    } else if (e.code == PricingErrorCodes.duplicateActiveRule) {
      final conflict = priceRuleConflictFromDetails(e.details);
      final conflictingId =
          e.details?['conflictingRuleId'] as String? ?? conflict?.id;
      final nextEditing = editing.copyWith(
        isSubmitting: false,
        conflictingRuleId: conflictingId,
        conflict: conflict,
      );
      _lastEditing = nextEditing;
      emit(
        PriceRuleFormError(
          code: e.code,
          fieldErrors: _parseFieldErrors(e),
        ),
      );
      emit(nextEditing);
    } else {
      emit(
        PriceRuleFormError(
          code: e.code,
          fieldErrors: _parseFieldErrors(e),
        ),
      );
      emit(editing.copyWith(isSubmitting: false));
    }
  }

  Future<void> confirmOverwrite({String? changeReason}) async {
    final current = _editingOrNew();
    emit(current.copyWith(isSubmitting: true));

    try {
      if (_mode == PriceRuleFormMode.create) {
        await _createRule(current, acknowledgeOverwrite: true);
      } else {
        await _updateRule(
          current,
          changeReason: changeReason,
          acknowledgeOverwrite: true,
        );
      }
    } on AppException catch (e) {
      if (isClosed) return;
      await _handleBlocked(e);
    } catch (_) {
      if (isClosed) return;
      final editing = _editingOrNew();
      emit(const PriceRuleFormError(code: PricingErrorCodes.systemError));
      emit(editing.copyWith(isSubmitting: false));
    }
  }

  Future<void> _createRule(
    PriceRuleFormEditing form, {
    bool acknowledgeOverwrite = false,
  }) async {
    _idempotencyKey ??= _generateIdempotencyKey();
    final result = await _repository.create(
      customerId: form.customerId!,
      productId: form.productId!,
      productUnitId: form.productUnitId!,
      rulePriceMinor: form.rulePriceMinor!,
      currencyCode: form.currencyCode,
      effectiveFrom: form.effectiveFrom!,
      effectiveTo: form.effectiveTo,
      note: form.note,
      acknowledgeFloorWarning: form.isBelowFloor,
      acknowledgeOverwrite: acknowledgeOverwrite,
      idempotencyKey: _idempotencyKey!,
    );
    if (isClosed) return;
    emit(PriceRuleFormSuccess(rule: result.rule));
  }

  Future<void> _updateRule(
    PriceRuleFormEditing form, {
    String? changeReason,
    bool acknowledgeOverwrite = false,
  }) async {
    final rule = _existingRule!;
    final result = await _repository.update(
      ruleId: rule.id,
      expectedVersion: rule.version,
      rulePriceMinor: form.rulePriceMinor!,
      effectiveFrom: form.effectiveFrom!,
      effectiveTo: form.effectiveTo,
      note: form.note,
      changeReason: changeReason,
      acknowledgeFloorWarning: form.isBelowFloor,
      acknowledgeOverwrite: acknowledgeOverwrite,
    );
    if (isClosed) return;
    emit(PriceRuleFormSuccess(rule: result));
  }

  bool _computeDirty(PriceRuleFormEditing next) {
    if (_mode == PriceRuleFormMode.edit) {
      final rule = _existingRule;
      if (rule == null) return false;
      final priceChanged = next.rulePriceMinor != rule.price.amountMinor;
      final datesChanged = priceRuleDatesChanged(
        fromA: next.effectiveFrom,
        toA: next.effectiveTo,
        fromB: rule.effectivePeriod.effectiveFrom,
        toB: rule.effectivePeriod.effectiveTo,
      );
      final noteChanged =
          _normalizeNote(next.note) != _normalizeNote(rule.note);
      return priceChanged || datesChanged || noteChanged;
    }

    final fromChanged = priceRuleDatesChanged(
      fromA: next.effectiveFrom,
      toA: null,
      fromB: _createDefaultFrom,
      toB: null,
    );
    return next.customerId != null ||
        next.productId != null ||
        next.productUnitId != null ||
        next.rulePriceMinor != null ||
        next.effectiveTo != null ||
        _normalizeNote(next.note) != null ||
        fromChanged;
  }

  static String? _normalizeNote(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static DateTime _calendarUtc(DateTime value) =>
      DateTime.utc(value.year, value.month, value.day);

  PriceRuleFormEditing _editingOrNew() {
    final s = state;
    return s is PriceRuleFormEditing
        ? s
        : PriceRuleFormEditing(mode: _mode, seed: _seed);
  }

  Map<String, String> _parseFieldErrors(AppException e) {
    return {};
  }

  String _generateIdempotencyKey() {
    final now = DateTime.now().millisecondsSinceEpoch;
    return 'form_$now';
  }
}

const _sentinel = Object();
