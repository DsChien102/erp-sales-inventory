import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../data/models.dart';
import '../../../logic/product_price_view.dart';
import '../../../logic/store_price_rule_settings_cubit.dart';
import '../../../logic/store_price_rule_settings_state.dart';
import '../../routing/product_leave_guard.dart';
import '../../routing/product_subroute_page.dart';
import '../../utils/catalog_currency_formatters.dart';
import '../../widgets/settings/settings_widgets.dart';
import '../../widgets/settings/store_rule_edit_bodies.dart';
import '../../widgets/store_price_rule_save_confirm_sheet.dart';
import '../../widgets/unsaved_changes_confirm_sheet.dart';

/// SP-19 Chỉnh sửa khung giá cửa hàng (Q24, Q25, Q26, R4, R5).
class EditStorePriceRulePage extends StatefulWidget {
  const EditStorePriceRulePage({
    super.key,
    this.existingRule,
  });

  final StorePriceRuleDto? existingRule;

  @override
  State<EditStorePriceRulePage> createState() => _EditStorePriceRulePageState();
}

class _EditStorePriceRulePageState extends State<EditStorePriceRulePage> {
  final _listMarkupController = TextEditingController();
  final _floorMarkupController = TextEditingController();
  final _basePriceExampleController = TextEditingController(
    text: formatCatalogCurrencyAmount(_defaultExampleBasePrice) ?? '',
  );

  static const double _defaultExampleBasePrice = 100000;

  double? _initialListPct;
  double? _initialFloorPct;
  bool _seeded = false;
  bool _leaving = false;

  String _formatPctComma(double ratio) => (ratio * 100).toStringAsFixed(1).replaceAll('.', ',');

  @override
  void initState() {
    super.initState();
    final cubit = context.read<StorePriceRuleSettingsCubit>();
    if (widget.existingRule != null) {
      _seedRule(widget.existingRule);
    } else if (cubit.state.status == StoreRuleLoadStatus.loaded || cubit.state.rule != null) {
      _seedRule(cubit.state.rule);
    }
    ProductLeaveGuard.register(_confirmLeave);
  }

  void _seedRule(StorePriceRuleDto? rule) {
    if (_seeded) return;
    _seeded = true;
    if (rule != null) {
      _initialListPct = double.parse((rule.listMarkupRatio * 100).toStringAsFixed(1));
      _initialFloorPct = double.parse((rule.floorMarkupRatio * 100).toStringAsFixed(1));
      _listMarkupController.text = _formatPctComma(rule.listMarkupRatio);
      _floorMarkupController.text = _formatPctComma(rule.floorMarkupRatio);
    }
  }

  @override
  void dispose() {
    ProductLeaveGuard.unregister(_confirmLeave);
    _listMarkupController.dispose();
    _floorMarkupController.dispose();
    _basePriceExampleController.dispose();
    super.dispose();
  }

  double? _parseListMarkup() => parseMarginInput(_listMarkupController.text);

  double? _parseFloorMarkup() => parseMarginInput(_floorMarkupController.text);

  double? _parseExampleBasePrice() =>
      parseCatalogCurrencyAmount(_basePriceExampleController.text)?.toDouble();

  String? get _listMarkupError {
    final text = _listMarkupController.text.trim();
    if (text.isEmpty) return null;
    final val = _parseListMarkup();
    if (val == null) return 'Giá trị không hợp lệ';
    if (val < 0) return 'Giá trị phải lớn hơn hoặc bằng 0';
    return null;
  }

  String? get _floorMarkupError {
    final text = _floorMarkupController.text.trim();
    if (text.isEmpty) return null;
    final val = _parseFloorMarkup();
    if (val == null) return 'Giá trị không hợp lệ';
    if (val < 0) return 'Giá trị phải lớn hơn hoặc bằng 0';
    final listVal = _parseListMarkup();
    if (listVal != null && val > listVal) {
      return 'Giá sàn không được lớn hơn giá niêm yết.';
    }
    return null;
  }

  bool get _hasChanges {
    final listVal = _parseListMarkup();
    final floorVal = _parseFloorMarkup();
    if (_initialListPct == null && _initialFloorPct == null) {
      return _listMarkupController.text.trim().isNotEmpty ||
          _floorMarkupController.text.trim().isNotEmpty;
    }
    return listVal != _initialListPct || floorVal != _initialFloorPct;
  }

  bool get _canSubmit {
    final listVal = _parseListMarkup();
    final floorVal = _parseFloorMarkup();
    if (listVal == null || floorVal == null) return false;
    if (_listMarkupError != null || _floorMarkupError != null) return false;
    return _hasChanges;
  }

  void _stepMarkup(TextEditingController controller, double delta) {
    final current = parseMarginInput(controller.text) ?? 0.0;
    final next = (current + delta).clamp(0.0, 9999.0);
    controller.text = next.toStringAsFixed(1).replaceAll('.', ',');
    setState(() {});
  }

  Future<bool> _confirmLeave() async {
    if (!_hasChanges || _leaving) return true;
    final leave = await UnsavedChangesConfirmSheet.show(context);
    return leave == true;
  }

  Future<void> _handleLeave() async {
    if (await _confirmLeave() && mounted) {
      _leaving = true;
      context.pop();
    }
  }

  Future<void> _handleSave() async {
    final confirmed = await showStorePriceRuleSaveConfirmSheet(context);
    if (confirmed != true || !mounted) return;

    final listMarkup = _parseListMarkup()!;
    final floorMarkup = _parseFloorMarkup()!;
    final err = await context.read<StorePriceRuleSettingsCubit>().saveRule(
      listMarkupRatio: listMarkup / 100,
      floorMarkupRatio: floorMarkup / 100,
    );
    if (!mounted) return;
    if (err != null) {
      VToast.show(
        context,
        title: 'Lỗi',
        message: err,
        type: VToastType.danger,
      );
      return;
    }
    _leaving = true;
    VToast.show(
      context,
      title: 'Thành công',
      message: 'Đã cập nhật khung giá cửa hàng.',
      type: VToastType.success,
    );
    context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final isDialog = ProductSubrouteScope.maybeOf(context)?.isDialog ?? false;

    return BlocConsumer<StorePriceRuleSettingsCubit, StorePriceRuleSettingsState>(
      listenWhen: (_, cur) =>
          !_seeded && (cur.status == StoreRuleLoadStatus.loaded || cur.rule != null),
      listener: (context, state) {
        setState(() => _seedRule(state.rule));
      },
      builder: (context, state) {
        final loadingInitial =
            !_seeded &&
            (state.status == StoreRuleLoadStatus.initial ||
                state.status == StoreRuleLoadStatus.loading);
        if (loadingInitial) {
          return const SizedBox(
            height: 220,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        // Review T2-F6 #2: tải lỗi mà chưa có khung → không cho nhập form trống
        // (lưu sẽ ghi đè khung đang có trên máy chủ).
        if (!_seeded && state.status == StoreRuleLoadStatus.failure) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SettingsStateBody.error(
                message: state.loadError ?? 'Không tải được khung giá.',
                canRetry: state.loadErrorRetryable,
                onRetry: () => context.read<StorePriceRuleSettingsCubit>().loadRule(),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: VButton(
                  label: 'Đóng',
                  variant: VButtonVariant.secondary,
                  onPressed: () => context.pop(),
                ),
              ),
            ],
          );
        }

        return PopScope(
          canPop: !_hasChanges || _leaving,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            await _handleLeave();
          },
          child: isDialog
              ? StoreRuleEditWebBody(
                  listController: _listMarkupController,
                  floorController: _floorMarkupController,
                  basePriceController: _basePriceExampleController,
                  listError: _listMarkupError,
                  floorError: _floorMarkupError,
                  listMarkupPct: _parseListMarkup(),
                  floorMarkupPct: _parseFloorMarkup(),
                  basePriceExample: _parseExampleBasePrice(),
                  onStepList: (d) => _stepMarkup(_listMarkupController, d),
                  onStepFloor: (d) => _stepMarkup(_floorMarkupController, d),
                  onChanged: () => setState(() {}),
                  saveEnabled: _canSubmit && !state.isSaving,
                  isSaving: state.isSaving,
                  onCancel: state.isSaving ? null : _handleLeave,
                  onSave: _handleSave,
                )
              : StoreRuleEditMobileBody(
                  listController: _listMarkupController,
                  floorController: _floorMarkupController,
                  basePriceController: _basePriceExampleController,
                  listError: _listMarkupError,
                  floorError: _floorMarkupError,
                  listMarkupPct: _parseListMarkup(),
                  floorMarkupPct: _parseFloorMarkup(),
                  basePriceExample: _parseExampleBasePrice(),
                  onStepList: (d) => _stepMarkup(_listMarkupController, d),
                  onStepFloor: (d) => _stepMarkup(_floorMarkupController, d),
                  onChanged: () => setState(() {}),
                  saveEnabled: _canSubmit && !state.isSaving,
                  isSaving: state.isSaving,
                  onCancel: state.isSaving ? null : _handleLeave,
                  onSave: _handleSave,
                ),
        );
      },
    );
  }
}
