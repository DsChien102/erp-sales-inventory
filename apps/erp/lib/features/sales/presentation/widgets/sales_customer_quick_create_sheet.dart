import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_compose_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/shared/sales_customer_selection.dart';
import '../support/sales_external_lookups.dart';
import 'common/sales_stacked_prompt.dart';
import 'sales_customer_quick_create_form.dart';
import 'web/sales_form_dialog_frame.dart';

abstract final class SalesCustomerQuickCreateSheet {
  static Future<SalesCustomerSelection?> show(
    BuildContext context, {
    required SalesCustomerDuplicateCheckFn checkDuplicate,
    required SalesCustomerCreateFn createCustomer,
  }) {
    final wide = composeUsesWebLayout(MediaQuery.sizeOf(context));
    if (wide) {
      return showDialog<SalesCustomerSelection>(
        context: context,
        useRootNavigator: true,
        barrierDismissible: false,
        barrierColor: VColors.neutral900.withValues(alpha: 0.48),
        builder: (dialogContext) => Semantics(
          label: 'Tạo nhanh khách hàng',
          scopesRoute: true,
          explicitChildNodes: true,
          child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.all(16),
            child: _QuickCreateCustomerSheet(
              wide: true,
              checkDuplicate: checkDuplicate,
              createCustomer: createCustomer,
              maxBodyHeight: MediaQuery.sizeOf(dialogContext).height * 0.92,
            ),
          ),
        ),
      );
    }

    return showModalBottomSheet<SalesCustomerSelection>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false, // Q14: vuốt xuống không bỏ qua PopScope
      useSafeArea: true,
      builder: (sheetContext) {
        final media = MediaQuery.of(sheetContext);
        final bottomInset = media.viewInsets.bottom;
        final topSafe = media.viewPadding.top;
        final availableHeight = media.size.height - topSafe - bottomInset;
        final maxBodyHeight = (availableHeight - 36).clamp(180.0, media.size.height);

        return Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: VBottomSheet(
              semanticLabel: 'Tạo nhanh khách hàng',
              maxHeightFraction: 1.0,
              child: SafeArea(
                top: false,
                child: _QuickCreateCustomerSheet(
                  wide: false,
                  checkDuplicate: checkDuplicate,
                  createCustomer: createCustomer,
                  maxBodyHeight: maxBodyHeight,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _QuickCreateCustomerSheet extends StatefulWidget {
  const _QuickCreateCustomerSheet({
    required this.wide,
    required this.checkDuplicate,
    required this.createCustomer,
    required this.maxBodyHeight,
  });

  final bool wide;
  final SalesCustomerDuplicateCheckFn checkDuplicate;
  final SalesCustomerCreateFn createCustomer;
  final double maxBodyHeight;

  @override
  State<_QuickCreateCustomerSheet> createState() => _QuickCreateCustomerSheetState();
}

class _QuickCreateCustomerSheetState extends State<_QuickCreateCustomerSheet> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _taxCodeController = TextEditingController();
  final _addressController = TextEditingController();

  QuickCustomerType _type = QuickCustomerType.person;
  String? _nameError;
  String? _phoneError;
  String? _operationError;
  bool _moreOpen = false;
  bool _submitting = false;
  bool _leaveConfirmOpen = false;

  bool get _isDirty =>
      _nameController.text.trim().isNotEmpty ||
      _phoneController.text.trim().isNotEmpty ||
      _taxCodeController.text.trim().isNotEmpty ||
      _addressController.text.trim().isNotEmpty;

  bool get _hasMoreContent =>
      _taxCodeController.text.trim().isNotEmpty || _addressController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    void mark() {
      if (mounted) setState(() {});
    }

    _nameController.addListener(mark);
    _phoneController.addListener(mark);
    _taxCodeController.addListener(mark);
    _addressController.addListener(mark);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _taxCodeController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<bool> _confirmDiscard() async {
    if (_leaveConfirmOpen) return false;
    _leaveConfirmOpen = true;
    final discard = await showSalesStackedPrompt<bool>(
      context,
      wide: widget.wide,
      tone: VComponentTone.danger,
      semanticLabel: 'Bỏ thay đổi chưa lưu',
      builder: (promptContext) => VPagePadding(
        child: Column(
          key: const Key('wgt_sg04_discard_unsaved_sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VText(
              'Bỏ thay đổi chưa lưu?',
              variant: VTextVariant.headingH4,
              color: promptContext.vColors.danger,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const VGap.sm(),
            VText(
              'Thông tin khách hàng đang nhập sẽ không được lưu.',
              variant: VTextVariant.bodySmall,
              color: promptContext.vColors.textSecondary,
            ),
            const VGap.md(),
            VButton(
              key: const Key('btn_sg04_discard_confirm'),
              label: 'Bỏ thay đổi',
              variant: VButtonVariant.secondary,
              tone: VComponentTone.danger,
              fullWidth: true,
              onPressed: () => Navigator.of(promptContext).pop(true),
            ),
            const VGap.sm(),
            VButton(
              key: const Key('btn_sg04_discard_continue'),
              label: 'Tiếp tục nhập',
              variant: VButtonVariant.secondary,
              fullWidth: true,
              onPressed: () => Navigator.of(promptContext).pop(false),
            ),
            const VGap.sm(),
          ],
        ),
      ),
    );
    _leaveConfirmOpen = false;
    return discard == true;
  }

  Future<void> _requestClose() async {
    if (_submitting) return; // Q14
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_isDirty) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    final discard = await _confirmDiscard();
    if (discard && mounted) Navigator.of(context).pop();
  }

  void _toggleMore() {
    if (_moreOpen && _hasMoreContent) return; // Q12
    setState(() => _moreOpen = !_moreOpen);
  }

  bool _validate() {
    final name = _nameController.text.trim();
    setState(() {
      _nameError = name.isEmpty ? 'Vui lòng nhập tên khách hàng' : null;
      _phoneError = VPhoneValidator.validate(_phoneController.text, isRequired: true);
    });
    return _nameError == null && _phoneError == null;
  }

  /// `true` = chọn khách này, `false` = "Vẫn tạo mới", `null` = hộp bị đóng
  /// ngang (Esc / chạm nền / vuốt) → huỷ, không tạo khách.
  Future<bool?> _confirmDuplicate(SalesCustomerListItemVm duplicate) async {
    final byTax = duplicate.matchedByTaxCode;
    final bannerTitle = byTax ? 'Trùng mã số thuế' : 'Trùng số điện thoại';
    final bannerValue = byTax ? duplicate.taxCode : duplicate.phone;
    final useExisting = await showSalesStackedPrompt<bool>(
      context,
      wide: widget.wide,
      semanticLabel: 'Có thể khách hàng đã tồn tại',
      builder: (promptContext) => VPagePadding(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const VText(
              'Có thể khách hàng đã tồn tại',
              variant: VTextVariant.headingH4,
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const VGap.sm(),
            VBanner(
              status: VBannerStatus.warning,
              title: bannerTitle,
              description: '$bannerValue trùng với ${duplicate.displayName}.',
            ),
            if (duplicate.isBlocked) ...[
              const VGap.sm(),
              VText(
                'Khách này không còn hoạt động hoặc không có vai trò khách hàng.',
                variant: VTextVariant.bodySmall,
                color: promptContext.vColors.danger,
              ),
            ],
            const VGap.md(),
            if (!duplicate.isBlocked) ...[
              VButton(
                key: const Key('btn_sg04_duplicate_choose_existing'),
                label: 'Chọn khách hàng này',
                onPressed: () => Navigator.of(promptContext).pop(true),
              ),
              const VGap.sm(),
            ],
            VButton(
              key: const Key('btn_sg04_duplicate_force_create'),
              label: 'Vẫn tạo mới',
              variant: VButtonVariant.secondary,
              onPressed: () => Navigator.of(promptContext).pop(false),
            ),
          ],
        ),
      ),
    );
    return useExisting;
  }

  SalesQuickCustomerDraft _buildDraft() {
    return SalesQuickCustomerDraft(
      type: _type == QuickCustomerType.person
          ? SalesQuickCustomerType.person
          : SalesQuickCustomerType.organization,
      displayName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      taxCode: _nullable(_taxCodeController.text),
      address: _nullable(_addressController.text),
    );
  }

  String? _nullable(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!_validate()) return;
    setState(() {
      _operationError = null;
      _submitting = true;
    });

    try {
      final draft = _buildDraft();
      final duplicate = await widget.checkDuplicate(draft);
      if (!mounted) return;

      if (duplicate != null) {
        final chooseExisting = await _confirmDuplicate(duplicate);
        if (!mounted || chooseExisting == null) return;
        if (chooseExisting && !duplicate.isBlocked) {
          Navigator.of(context).pop(duplicate.toSelection());
          return;
        }
      }

      final created = await widget.createCustomer(
        draft,
        confirmDuplicate: duplicate != null,
      );
      if (!mounted) return;
      Navigator.of(context).pop(created);
    } catch (error) {
      if (!mounted) return;
      final message = error is SalesCustomerOperationException
          ? error.message
          : 'Không thể kết nối để tạo khách hàng. Vui lòng thử lại.';
      setState(() => _operationError = message);
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = SalesCustomerQuickCreateForm(
      wide: widget.wide,
      type: _type,
      onTypeChanged: (val) => setState(() => _type = val),
      nameController: _nameController,
      phoneController: _phoneController,
      taxCodeController: _taxCodeController,
      addressController: _addressController,
      nameError: _nameError,
      phoneError: _phoneError,
      operationError: _operationError,
      moreOpen: _moreOpen,
      onToggleMore: _toggleMore,
      onNameChanged: () => setState(() => _nameError = null),
      onPhoneChanged: () => setState(() => _phoneError = null),
      submitting: _submitting,
    );

    final content = widget.wide
        ? CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): _requestClose,
            },
            child: Focus(
              autofocus: true,
              child: _buildWideDialog(context, form),
            ),
          )
        : _buildNarrowSheet(context, form);

    return PopScope(
      canPop: !_isDirty && !_submitting,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _requestClose();
      },
      child: content,
    );
  }

  Widget _buildWideDialog(BuildContext context, Widget form) {
    return SalesFormDialogFrame(
      width: 600, // t5.css:1068
      title: 'Tạo nhanh khách hàng',
      subtitle: 'Chỉ nhập thông tin cần thiết để tiếp tục bán hàng.',
      headerDivider: true,
      onClose: _submitting ? null : _requestClose,
      closeKey: const Key('btn_sg04_quick_create_close'),
      body: form,
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SizedBox(
            height: 40, // t5.css:1079
            child: VButton(
              key: const Key('btn_sg04_quick_create_cancel'),
              label: 'Hủy',
              variant: VButtonVariant.secondary,
              onPressed: _submitting ? null : _requestClose,
            ),
          ),
          const SizedBox(width: 8), // t5.css:1078
          SizedBox(
            height: 40, // t5.css:1079
            child: VButton(
              key: const Key('btn_sg04_quick_create_submit'),
              label: 'Tạo & chọn khách hàng',
              isLoading: _submitting,
              onPressed: _submitting ? null : _submit,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNarrowSheet(BuildContext context, Widget form) {
    final colors = context.vColors;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: widget.maxBodyHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 8, 0), // t5.css:1698
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Tạo nhanh khách hàng',
                    style: VTypography.headingH3.copyWith(
                      height: 26 / 18, // t5.css:1699
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                Semantics(
                  button: true,
                  label: 'Đóng',
                  enabled: !_submitting,
                  child: Opacity(
                    opacity: _submitting ? 0.45 : 1.0,
                    child: Material(
                      color: Colors.transparent,
                      shape: const CircleBorder(),
                      child: InkWell(
                        key: const Key('btn_sg04_quick_create_close'),
                        customBorder: const CircleBorder(),
                        onTap: _submitting ? null : _requestClose,
                        child: SizedBox(
                          width: 44, // t5.css:1700
                          height: 44,
                          child: Center(
                            child: VIcon(
                              icon: VIcons.close,
                              size: 20, // t5.css:1700
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14), // t5.css:1701
            child: Text(
              'Chỉ nhập thông tin cần thiết để tiếp tục bán hàng.',
              style: VTypography.bodySmall.copyWith(
                height: 20 / 13,
                color: colors.textSecondary,
              ),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: form,
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4), // t5.css:1712
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: colors.borderDefault),
              ),
            ),
            child: SizedBox(
              height: 48, // t5.css:1713
              child: VButton(
                key: const Key('btn_sg04_quick_create_submit'),
                label: 'Tạo & chọn khách hàng',
                fullWidth: true,
                isLoading: _submitting,
                onPressed: _submitting ? null : _submit,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
