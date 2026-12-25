import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/vietqr/vietqr_banks.dart';
import 'package:erp/core/vietqr/vietqr_code.dart';
import 'package:erp/core/vietqr/vietqr_payload.dart';
import 'package:erp/core/widgets/flow/flow_layout.dart';
import 'package:erp/core/widgets/web_list/web_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../data/payment_account_repository.dart';
import '../../logic/payment_account_cubit.dart';
import 'bank_picker_sheet.dart';

/// Thiết lập → Tài khoản nhận tiền (TH-05 US-02.7): một tài khoản cho mỗi tổ chức,
/// dùng để tạo mã VietQR ở màn Thanh toán.
class PaymentAccountPage extends StatelessWidget {
  const PaymentAccountPage({super.key, required this.repository});

  final PaymentAccountRepository repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PaymentAccountCubit(repository: repository)..load(),
      child: const _PaymentAccountView(),
    );
  }
}

class _PaymentAccountView extends StatefulWidget {
  const _PaymentAccountView();

  @override
  State<_PaymentAccountView> createState() => _PaymentAccountViewState();
}

class _PaymentAccountViewState extends State<_PaymentAccountView> {
  final _numberController = TextEditingController();
  final _nameController = TextEditingController();
  String? _bankBin;
  bool _showErrors = false;
  bool _leaving = false;

  static final _numberPattern = RegExp(r'^[0-9A-Z]{4,19}$');

  @override
  void initState() {
    super.initState();
    _numberController.addListener(_onChanged);
    _nameController.addListener(_onChanged);
  }

  @override
  void dispose() {
    _numberController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _onChanged() => setState(() {});

  String get _number => _numberController.text.replaceAll(' ', '').toUpperCase();

  String get _name => stripVietnamese(
    _nameController.text,
  ).toUpperCase().replaceAll(RegExp(r'\s+'), ' ').trim();

  String? get _bankError => _bankBin == null ? 'Vui lòng chọn ngân hàng' : null;

  String? get _numberError => _number.isEmpty
      ? 'Vui lòng nhập số tài khoản'
      : (_numberPattern.hasMatch(_number) ? null : 'Số tài khoản gồm 4–19 chữ số hoặc chữ cái');

  String? get _nameError => _name.isEmpty ? 'Vui lòng nhập tên chủ tài khoản' : null;

  void _seed(PaymentAccountState state) {
    final account = state.account;
    _bankBin = account?.bankBin;
    _numberController.text = account?.accountNumber ?? '';
    _nameController.text = account?.accountName ?? '';
  }

  bool _hasChanges(PaymentAccountState state) {
    if (state.status != PaymentAccountStatus.ready) return false;
    final account = state.account;
    return _bankBin != account?.bankBin ||
        _number != (account?.accountNumber ?? '') ||
        _name != (account?.accountName ?? '');
  }

  void _leave() {
    setState(() => _leaving = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/more/settings');
      }
    });
  }

  void _cancel(PaymentAccountState state) {
    if (!_hasChanges(state)) {
      _leave();
      return;
    }
    showVConfirmDialog(
      context: context,
      title: 'Bỏ thay đổi?',
      message: 'Các thay đổi chưa lưu sẽ bị mất.',
      cancelLabel: 'Tiếp tục sửa',
      actionLabel: 'Bỏ thay đổi',
      isDestructive: true,
      onAction: () {
        if (mounted) _leave();
      },
    );
  }

  Future<void> _save() async {
    if (_bankError != null || _numberError != null || _nameError != null) {
      setState(() => _showErrors = true);
      return;
    }
    final cubit = context.read<PaymentAccountCubit>();
    final result = await cubit.save(
      bankBin: _bankBin!,
      accountNumber: _number,
      accountName: _name,
    );
    if (!mounted) return;
    switch (result) {
      case PaymentAccountSaveResult.saved:
        VToast.show(
          context,
          title: 'Đã lưu tài khoản nhận tiền',
          message: 'Mã QR ở màn Thanh toán sẽ dùng tài khoản này.',
          type: VToastType.success,
        );
        _leave();
      case PaymentAccountSaveResult.stateChanged:
        VToast.show(
          context,
          title: 'Dữ liệu đã thay đổi',
          message: 'Tài khoản vừa được sửa ở nơi khác. Đã tải lại bản mới.',
          type: VToastType.warning,
        );
        await cubit.load();
      case PaymentAccountSaveResult.failed:
        VToast.show(
          context,
          title: 'Không lưu được',
          message: cubit.state.errorMessage ?? 'Vui lòng thử lại.',
          type: VToastType.danger,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PaymentAccountCubit, PaymentAccountState>(
      listenWhen: (a, b) =>
          a.status == PaymentAccountStatus.loading && b.status == PaymentAccountStatus.ready,
      listener: (_, state) => setState(() => _seed(state)),
      builder: (context, state) {
        final wide = WebPageScaffold.appliesTo(context);
        final Widget body = switch (state.status) {
          PaymentAccountStatus.loading => const Center(child: VLoading(size: 40)),
          PaymentAccountStatus.failure => Center(
            child: Padding(
              padding: const EdgeInsets.all(VSpacing.space4),
              child: VBanner(
                status: VBannerStatus.error,
                title: 'Không tải được tài khoản nhận tiền',
                description: state.errorMessage,
                footer: VButton(
                  label: 'Thử lại',
                  variant: VButtonVariant.secondary,
                  size: VButtonSize.small,
                  onPressed: context.read<PaymentAccountCubit>().load,
                ),
              ),
            ),
          ),
          PaymentAccountStatus.ready => _buildForm(context, state, wide),
        };
        return PopScope(
          canPop: _leaving || !_hasChanges(state),
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _cancel(state);
          },
          child: wide
              ? WebPageScaffold(
                  title: 'Tài khoản nhận tiền',
                  subtitle: 'Dùng để tạo mã VietQR khi khách chuyển khoản',
                  body: body,
                )
              : VPageScaffold(
                  title: 'Tài khoản nhận tiền',
                  bottomBar: state.status == PaymentAccountStatus.ready
                      ? Padding(
                          padding: const EdgeInsets.all(VSpacing.screenMobile),
                          child: _saveButton(state, fullWidth: true),
                        )
                      : null,
                  body: body,
                ),
        );
      },
    );
  }

  Widget _saveButton(PaymentAccountState state, {bool fullWidth = false}) => VButton(
    key: const Key('btn_payment_account_save'),
    label: 'Lưu tài khoản',
    tone: VComponentTone.success,
    fullWidth: fullWidth,
    isLoading: state.saving,
    onPressed: state.saving || !_hasChanges(state) ? null : _save,
  );

  Widget _buildForm(BuildContext context, PaymentAccountState state, bool wide) {
    final fields = _fields(context, state);
    final preview = _preview(context);
    if (!wide) {
      return ListView(
        padding: const EdgeInsets.all(VSpacing.screenMobile),
        children: [fields, const SizedBox(height: VSpacing.space6), preview],
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: FlowCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  fields,
                  const SizedBox(height: VSpacing.space6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      VButton(
                        key: const Key('btn_payment_account_cancel'),
                        label: 'Hủy',
                        variant: VButtonVariant.secondary,
                        onPressed: state.saving ? null : () => _cancel(state),
                      ),
                      const SizedBox(width: VSpacing.space3),
                      _saveButton(state),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(width: 380, child: FlowCard(child: preview)),
        ],
      ),
    );
  }

  Widget _fields(BuildContext context, PaymentAccountState state) {
    final colors = context.vColors;
    final bank = VietQrBank.byBin(_bankBin);
    final bankError = _showErrors ? _bankError : null;
    final numberError = _showErrors ? _numberError : null;
    final nameError = _showErrors ? _nameError : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VField(
          invalid: bankError != null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const VFieldLabel('Ngân hàng', isRequired: true),
              Semantics(
                button: true,
                label: 'Chọn ngân hàng',
                child: Material(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(VRadius.input),
                  child: InkWell(
                    key: const Key('input_payment_bank'),
                    borderRadius: BorderRadius.circular(VRadius.input),
                    onTap: state.saving
                        ? null
                        : () async {
                            final picked = await showBankPicker(context, selectedBin: _bankBin);
                            if (picked != null && mounted) {
                              setState(() => _bankBin = picked.bin);
                            }
                          },
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(VRadius.input),
                        border: Border.all(
                          color: bankError != null ? colors.danger : colors.borderStrong,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              bank == null ? 'Chọn ngân hàng' : '${bank.shortName} · ${bank.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: VTypography.bodyDefault.copyWith(
                                color: bank == null ? colors.textMuted : colors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          VIcon(icon: VIcons.chevronDown, size: 18, color: colors.textSecondary),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (bankError != null) VFieldError(bankError),
            ],
          ),
        ),
        const VGap.md(),
        VField(
          invalid: numberError != null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const VFieldLabel('Số tài khoản', isRequired: true),
              VTextField(
                key: const Key('input_payment_number'),
                controller: _numberController,
                enabled: !state.saving,
                hintText: 'Nhập số tài khoản',
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[0-9A-Za-z ]')),
                  LengthLimitingTextInputFormatter(24),
                ],
              ),
              if (numberError != null) VFieldError(numberError),
            ],
          ),
        ),
        const VGap.md(),
        VField(
          invalid: nameError != null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const VFieldLabel('Tên chủ tài khoản', isRequired: true),
              VTextField(
                key: const Key('input_payment_name'),
                controller: _nameController,
                enabled: !state.saving,
                hintText: 'NGUYEN VAN A',
                inputFormatters: [LengthLimitingTextInputFormatter(100)],
              ),
              if (nameError != null)
                VFieldError(nameError)
              else
                const VFieldDescription('Tự đổi sang chữ hoa không dấu, như trên app ngân hàng.'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _preview(BuildContext context) {
    final colors = context.vColors;
    final ready = _bankError == null && _numberError == null;
    final secondary = VTypography.bodySmall.copyWith(color: colors.textSecondary);
    return Column(
      children: [
        Text(
          'Xem trước mã QR',
          style: VTypography.bodyDefault.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        if (ready) ...[
          VietQrCode(
            key: const Key('wgt_payment_qr_preview'),
            payload: VietQrPayload.build(bankBin: _bankBin!, accountNumber: _number),
            size: 200,
            borderColor: colors.borderDefault,
          ),
          const SizedBox(height: 12),
          Text(
            _name.isEmpty ? _number : '$_number · $_name',
            textAlign: TextAlign.center,
            style: VTypography.bodyDefault.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Quét thử bằng app ngân hàng và so tên chủ tài khoản trước khi lưu.',
            textAlign: TextAlign.center,
            style: secondary,
          ),
        ] else
          Text(
            'Chọn ngân hàng và nhập số tài khoản để xem mã.',
            textAlign: TextAlign.center,
            style: secondary,
          ),
      ],
    );
  }
}
