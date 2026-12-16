import 'package:equatable/equatable.dart';

import '../data/models.dart';

/// Mode của form tạo/sửa giá riêng.
enum PriceRuleFormMode { create, edit }

/// Trạng thái cubit form tạo/sửa giá riêng (S1/S5 — SG-03).
sealed class PriceRuleFormState extends Equatable {
  const PriceRuleFormState();

  @override
  List<Object?> get props => [];
}

final class PriceRuleFormInitial extends PriceRuleFormState {
  const PriceRuleFormInitial();
}

/// F-01: Đang tải chi tiết khi mở thẳng `/pricing/:id/edit`.
final class PriceRuleFormLoading extends PriceRuleFormState {
  const PriceRuleFormLoading();
}

/// F-01: Tải chi tiết thất bại (`NOT_FOUND` hoặc lỗi khác).
final class PriceRuleFormLoadFailed extends PriceRuleFormState {
  const PriceRuleFormLoadFailed({required this.code});

  final String code;

  @override
  List<Object?> get props => [code];
}

final class PriceRuleFormEditing extends PriceRuleFormState {
  const PriceRuleFormEditing({
    this.mode = PriceRuleFormMode.create,
    this.seed = 0,
    this.customerId,
    this.customerName,
    this.customerRoleLabel,
    this.productId,
    this.productName,
    this.productUnitId,
    this.productUnitName,
    this.rulePriceMinor,
    this.currencyCode = 'VND',
    this.effectiveFrom,
    this.effectiveTo,
    this.note,
    this.listPriceMinor,
    this.floorPriceMinor,
    this.floorPriceHidden = true,
    this.conflictingRuleId,
    this.conflict,
    this.hasStateChanged = false,
    this.isDirty = false,
    this.fieldErrors = const {},
    this.isSubmitting = false,
    this.updatedByName,
    this.updatedAt,
  });

  final PriceRuleFormMode mode;

  /// Tăng mỗi lần nạp dữ liệu vào form (khởi tạo sửa, tải theo id, "Tải lại" — Q7/Q28).
  final int seed;

  final String? customerId;
  final String? customerName;

  /// Vai trò hiển thị (VD: Khách hàng) — từ picker.
  final String? customerRoleLabel;
  final String? productId;
  final String? productName;
  final String? productUnitId;
  final String? productUnitName;
  final int? rulePriceMinor;
  final String currencyCode;
  final DateTime? effectiveFrom;
  final DateTime? effectiveTo;
  final String? note;

  /// Giá niêm yết / sàn advisory (từ detail khi sửa; create context khi có).
  final int? listPriceMinor;
  final int? floorPriceMinor;
  final bool floorPriceHidden;
  final String? conflictingRuleId;
  final PriceRuleConflictDto? conflict;

  /// D-09 / F-07: Phiên bản rule đã thay đổi — giữ form + cần tải lại.
  final bool hasStateChanged;

  /// SC-06: Form đã có thay đổi chưa lưu (tạo: đã nhập; sửa: khác baseline).
  final bool isDirty;

  final Map<String, String> fieldErrors;
  final bool isSubmitting;
  final String? updatedByName;
  final DateTime? updatedAt;

  bool get isBelowFloor =>
      !floorPriceHidden &&
      floorPriceMinor != null &&
      rulePriceMinor != null &&
      rulePriceMinor! < floorPriceMinor!;

  bool get isValid =>
      customerId != null &&
      productId != null &&
      productUnitId != null &&
      rulePriceMinor != null &&
      rulePriceMinor! > 0 &&
      effectiveFrom != null;

  /// Nút Lưu sáng: hợp lệ, không đang lưu, không stale, và khi sửa phải đã thay đổi (Q7).
  bool get canSave =>
      isValid &&
      !isSubmitting &&
      !hasStateChanged &&
      (mode == PriceRuleFormMode.create || isDirty);

  /// D-05: Bảng so sánh giá khi đã có giá riêng + giá hiện tại/sàn.
  bool get showReadinessSummary =>
      rulePriceMinor != null &&
      rulePriceMinor! > 0 &&
      (listPriceMinor != null ||
          (!floorPriceHidden && floorPriceMinor != null));

  PriceRuleFormEditing copyWith({
    PriceRuleFormMode? mode,
    int? seed,
    String? customerId,
    String? customerName,
    Object? customerRoleLabel = _sentinel,
    String? productId,
    String? productName,
    Object? productUnitId = _sentinel,
    Object? productUnitName = _sentinel,
    Object? rulePriceMinor = _sentinel,
    String? currencyCode,
    DateTime? effectiveFrom,
    Object? effectiveTo = _sentinel,
    Object? note = _sentinel,
    Object? listPriceMinor = _sentinel,
    Object? floorPriceMinor = _sentinel,
    bool? floorPriceHidden,
    Object? conflictingRuleId = _sentinel,
    Object? conflict = _sentinel,
    bool? hasStateChanged,
    bool? isDirty,
    Map<String, String>? fieldErrors,
    bool? isSubmitting,
    Object? updatedByName = _sentinel,
    Object? updatedAt = _sentinel,
  }) {
    return PriceRuleFormEditing(
      mode: mode ?? this.mode,
      seed: seed ?? this.seed,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerRoleLabel: customerRoleLabel == _sentinel
          ? this.customerRoleLabel
          : customerRoleLabel as String?,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      productUnitId: productUnitId == _sentinel
          ? this.productUnitId
          : productUnitId as String?,
      productUnitName: productUnitName == _sentinel
          ? this.productUnitName
          : productUnitName as String?,
      rulePriceMinor: rulePriceMinor == _sentinel
          ? this.rulePriceMinor
          : rulePriceMinor as int?,
      currencyCode: currencyCode ?? this.currencyCode,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      effectiveTo: effectiveTo == _sentinel
          ? this.effectiveTo
          : effectiveTo as DateTime?,
      note: note == _sentinel ? this.note : note as String?,
      listPriceMinor: listPriceMinor == _sentinel
          ? this.listPriceMinor
          : listPriceMinor as int?,
      floorPriceMinor: floorPriceMinor == _sentinel
          ? this.floorPriceMinor
          : floorPriceMinor as int?,
      floorPriceHidden: floorPriceHidden ?? this.floorPriceHidden,
      conflictingRuleId: conflictingRuleId == _sentinel
          ? this.conflictingRuleId
          : conflictingRuleId as String?,
      conflict: conflict == _sentinel
          ? this.conflict
          : conflict as PriceRuleConflictDto?,
      hasStateChanged: hasStateChanged ?? this.hasStateChanged,
      isDirty: isDirty ?? this.isDirty,
      fieldErrors: fieldErrors ?? this.fieldErrors,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      updatedByName: updatedByName == _sentinel
          ? this.updatedByName
          : updatedByName as String?,
      updatedAt: updatedAt == _sentinel
          ? this.updatedAt
          : updatedAt as DateTime?,
    );
  }

  @override
  List<Object?> get props => [
    mode,
    seed,
    customerId,
    customerName,
    customerRoleLabel,
    productId,
    productName,
    productUnitId,
    productUnitName,
    rulePriceMinor,
    currencyCode,
    effectiveFrom,
    effectiveTo,
    note,
    listPriceMinor,
    floorPriceMinor,
    floorPriceHidden,
    conflictingRuleId,
    conflict,
    hasStateChanged,
    isDirty,
    fieldErrors,
    isSubmitting,
    updatedByName,
    updatedAt,
  ];
}

final class PriceRuleFormNoPermission extends PriceRuleFormState {
  const PriceRuleFormNoPermission();
}

final class PriceRuleFormSuccess extends PriceRuleFormState {
  const PriceRuleFormSuccess({required this.rule});

  final CustomerPriceRuleDetailDto rule;

  @override
  List<Object?> get props => [rule.id];
}

final class PriceRuleFormError extends PriceRuleFormState {
  const PriceRuleFormError({
    required this.code,
    this.fieldErrors = const {},
  });

  final String code;
  final Map<String, String> fieldErrors;

  @override
  List<Object?> get props => [code, fieldErrors];
}

// Sentinel để phân biệt null explicit vs không truyền.
const _sentinel = Object();
