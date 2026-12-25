import 'package:erp/core/bloc/safe_emit.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/core/idempotency_key.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_models.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_repository.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StockPolicyCubit extends Cubit<StockPolicyState> with SafeEmit<StockPolicyState> {
  final StockPolicyRepository _repository;
  final String Function() _newKey;

  String? _lastSinglePayload;
  String? _lastSingleKey;

  String? _lastExpiryPayload;
  String? _lastExpiryKey;

  StockPolicyCubit({
    required StockPolicyRepository repository,
    String Function() newKey = newIdempotencyKey,
  })  : _repository = repository,
        _newKey = newKey,
        super(const StockPolicyState());

  /// Tải thông tin chính sách và danh sách sản phẩm.
  Future<void> load() async {
    emit(state.copyWith(status: StockPolicyStatus.loading));
    try {
      final snapshot = await _repository.load();
      final defaultDays = snapshot.nearExpiryDays?.toString() ?? '';

      emit(
        state.copyWith(
          status: StockPolicyStatus.ready,
          snapshot: snapshot,
          expiryDraft: ExpiryDraft(defaultDays: defaultDays),
          clearSaveError: true,
        ),
      );
    } catch (e) {
      final appEx = AppException.from(e);
      emit(
        state.copyWith(
          status: StockPolicyStatus.loadError,
          saveError: appEx,
        ),
      );
    }
  }

  /// Tải lại, bỏ mọi nháp chưa lưu (dùng khi "Thử lại" sau lỗi tải).
  Future<void> reload() async {
    _lastSinglePayload = null;
    _lastSingleKey = null;
    _lastExpiryPayload = null;
    _lastExpiryKey = null;
    emit(const StockPolicyState(status: StockPolicyStatus.loading));
    await load();
  }

  /// Q10: Tải lại không phát `loading`, giữ tab / lọc / nháp ô mặc định.
  Future<void> reloadKeepingView() async {
    try {
      final snapshot = await _repository.load();
      emit(
        state.copyWith(
          status: StockPolicyStatus.ready,
          snapshot: snapshot,
          clearSaveError: true,
        ),
      );
    } catch (e) {
      final appEx = AppException.from(e);
      emit(
        state.copyWith(
          status: StockPolicyStatus.loadError,
          saveError: appEx,
        ),
      );
    }
  }

  /// Lọc danh sách: Tất cả / Chưa có ngưỡng.
  void setFilter(ThresholdFilter filter) {
    emit(state.copyWith(filter: filter));
  }

  /// Xoá lỗi lưu (vd. khi đóng hộp web).
  void clearSaveError() {
    if (state.saveError == null && state.lastFailedSave == null) return;
    emit(state.copyWith(clearSaveError: true));
  }

  /// Lưu ngưỡng một sản phẩm (hộp web, sheet iPhone, trang một SP).
  Future<bool> saveSingle(
    String productId,
    String threshold,
    String target,
  ) async {
    if (state.saving || state.readOnly || state.snapshot == null) return false;

    emit(state.copyWith(saving: true, clearSaveError: true));

    final changes = [
      ThresholdChange(
        productId: productId,
        threshold: int.parse(threshold.trim()),
        target: int.parse(target.trim()),
      ),
    ];

    final payload =
        '${changes.first.productId}:${changes.first.threshold}:${changes.first.target}';
    if (_lastSinglePayload != payload || _lastSingleKey == null) {
      _lastSinglePayload = payload;
      _lastSingleKey = _newKey();
    }

    try {
      final rev = await _repository.saveThresholds(
        idempotencyKey: _lastSingleKey!,
        expectedRevision: state.snapshot!.revision,
        changes: changes,
      );

      final newSnapshot = await _repository.load();
      _lastSinglePayload = null;
      _lastSingleKey = null;

      emit(
        state.copyWith(
          status: StockPolicyStatus.ready,
          snapshot: newSnapshot,
          savedRevision: rev,
          saving: false,
          clearSaveError: true,
        ),
      );
      return true;
    } catch (e) {
      final appEx = AppException.from(e);
      final isConflict = appEx.code == InventoryErrorCode.versionConflict ||
          appEx.code == AppErrorCode.stateChanged;

      emit(
        state.copyWith(
          saving: false,
          saveError: appEx,
          lastFailedSave: FailedSingleSave(
            productId: productId,
            threshold: threshold,
            target: target,
          ),
          status: isConflict ? StockPolicyStatus.conflict : state.status,
        ),
      );
      return false;
    }
  }

  /// Sửa số ngày cận hạn mặc định (ô iPhone).
  void editDefaultDays(String days) {
    emit(
      state.copyWith(
        expiryDraft: state.expiryDraft.copyWith(defaultDays: days),
        clearSaveError: true,
      ),
    );
  }

  List<NearExpiryOverride> _snapshotOverrides() {
    return (state.snapshot?.products ?? const [])
        .where((p) => p.nearExpiryDaysOverride != null)
        .map(
          (p) => NearExpiryOverride(
            productId: p.productId,
            days: p.nearExpiryDaysOverride!,
          ),
        )
        .toList();
  }

  Future<bool> _saveExpiryPayload({
    required int? defaultDays,
    required List<NearExpiryOverride> overrides,
    required FailedSaveAction failedAction,
    required bool syncDefaultDraftToSnapshot,
  }) async {
    if (state.saving || state.readOnly || state.snapshot == null) return false;

    final prevSavedDefault = state.snapshot!.nearExpiryDays?.toString() ?? '';
    final prevDraftDefault = state.expiryDraft.defaultDays;

    emit(state.copyWith(saving: true, clearSaveError: true));

    final payload =
        '$defaultDays:${overrides.map((o) => '${o.productId}:${o.days}').join(';')}';

    if (_lastExpiryPayload != payload || _lastExpiryKey == null) {
      _lastExpiryPayload = payload;
      _lastExpiryKey = _newKey();
    }

    try {
      final rev = await _repository.saveNearExpiry(
        idempotencyKey: _lastExpiryKey!,
        expectedRevision: state.snapshot!.revision,
        defaultDays: defaultDays,
        overrides: overrides,
      );

      final newSnapshot = await _repository.load();
      _lastExpiryPayload = null;
      _lastExpiryKey = null;

      final newSavedDefault = newSnapshot.nearExpiryDays?.toString() ?? '';
      // Q9: giữ nháp ô mặc định iPhone nếu khác giá trị đã lưu cũ.
      final draftChangedByUser =
          prevDraftDefault.trim() != prevSavedDefault.trim();
      final nextDraftDefault = (syncDefaultDraftToSnapshot || !draftChangedByUser)
          ? newSavedDefault
          : prevDraftDefault;

      emit(
        state.copyWith(
          status: StockPolicyStatus.ready,
          snapshot: newSnapshot,
          expiryDraft: ExpiryDraft(defaultDays: nextDraftDefault),
          savedRevision: rev,
          saving: false,
          clearSaveError: true,
        ),
      );
      return true;
    } catch (e) {
      final appEx = AppException.from(e);
      final isConflict = appEx.code == InventoryErrorCode.versionConflict ||
          appEx.code == AppErrorCode.stateChanged;

      emit(
        state.copyWith(
          saving: false,
          saveError: appEx,
          lastFailedSave: failedAction,
          status: isConflict ? StockPolicyStatus.conflict : state.status,
        ),
      );
      return false;
    }
  }

  /// Q9: Lưu số ngày cận hạn mặc định, giữ nguyên overrides từ snapshot.
  Future<bool> saveExpiryDefault(int? days) {
    return _saveExpiryPayload(
      defaultDays: days,
      overrides: _snapshotOverrides(),
      failedAction: FailedExpiryDefaultSave(days),
      syncDefaultDraftToSnapshot: true,
    );
  }

  /// Q9: Lưu / xoá số ngày riêng của một SP, dựng payload từ snapshot.
  Future<bool> saveExpiryOverride(String productId, int? days) {
    final overrides = _snapshotOverrides()
        .where((o) => o.productId != productId)
        .toList();
    if (days != null) {
      overrides.add(NearExpiryOverride(productId: productId, days: days));
    }
    return _saveExpiryPayload(
      defaultDays: state.snapshot?.nearExpiryDays,
      overrides: overrides,
      failedAction: FailedExpiryOverrideSave(
        productId: productId,
        days: days,
      ),
      syncDefaultDraftToSnapshot: false,
    );
  }

  /// Q9: Lưu từ thanh đáy iPhone (nháp mặc định + overrides từ snapshot).
  Future<bool> saveNearExpiry() async {
    if (!state.expiryDirty ||
        state.expiryHasError ||
        state.saving ||
        state.readOnly ||
        state.snapshot == null) {
      return false;
    }

    final defaultDays = state.expiryDraft.defaultDays.trim().isEmpty
        ? null
        : int.parse(state.expiryDraft.defaultDays.trim());

    return _saveExpiryPayload(
      defaultDays: defaultDays,
      overrides: _snapshotOverrides(),
      failedAction: const FailedNearExpirySave(),
      syncDefaultDraftToSnapshot: true,
    );
  }

  /// Gửi lại lệnh lưu vừa bị lỗi.
  Future<void> retryLastSave() async {
    final failed = state.lastFailedSave;
    if (failed == null) return;
    switch (failed) {
      case FailedSingleSave(:final productId, :final threshold, :final target):
        await saveSingle(productId, threshold, target);
      case FailedNearExpirySave():
        await saveNearExpiry();
      case FailedExpiryDefaultSave(:final days):
        await saveExpiryDefault(days);
      case FailedExpiryOverrideSave(:final productId, :final days):
        await saveExpiryOverride(productId, days);
    }
  }

  /// Đã hiển thị toast xong, xoá savedRevision.
  void consumeSavedRevision() {
    emit(state.copyWith(clearSavedRevision: true));
  }
}
