import 'dart:math' as math;

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/core/vietqr/vietqr_banks.dart';
import 'package:erp/core/vietqr/vietqr_code.dart';
import 'package:erp/core/vietqr/vietqr_payload.dart';
import 'package:erp/features/iam/data/models/payment_account.dart';
import 'package:erp/features/sales/logic/sales_transfer_account_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../common/sales_toast.dart';

String _bankName(PaymentAccount account) =>
    VietQrBank.byBin(account.bankBin)?.shortName ?? account.bankBin;

String _payload(PaymentAccount account, int amountMinor, String content) => VietQrPayload.build(
  bankBin: account.bankBin,
  accountNumber: account.accountNumber,
  amountMinor: amountMinor,
  content: content,
);

/// Hai cột "ô nhập | khung QR" trên web (← `.t5k-pay.has-qr`, t5.css:1172).
/// Hẹp quá thì khung QR xuống dưới. Khung bật/tắt không dựng lại [fields] để ô đang gõ
/// không mất con trỏ.
class SalesTransferQrLayout extends StatelessWidget {
  const SalesTransferQrLayout({super.key, required this.fields, this.qr});

  final Widget fields;
  final Widget? qr;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width < 640) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              fields,
              if (qr != null) ...[const SizedBox(height: 14), qr!],
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: qr == null ? width : 320, child: fields),
            if (qr != null) ...[const SizedBox(width: 28), Expanded(child: qr!)],
          ],
        );
      },
    );
  }
}

/// Khung QR web (← `qrPanel`, checkout-web.js; `.t5qr-box`, t5.css:1176).
class SalesTransferQrPanel extends StatelessWidget {
  const SalesTransferQrPanel({super.key, required this.amountMinor, required this.content});

  final int amountMinor;
  final String content;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return _TransferAccountBuilder(
      builder: (context, account) => _QrFrame(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            VietQrCode(
              key: const Key('wgt_transfer_qr'),
              payload: _payload(account, amountMinor, content),
              size: 136,
              borderColor: colors.borderDefault,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Khách quét mã để chuyển khoản',
                    style: VTypography.bodyDefault.copyWith(
                      height: 20 / 14,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _WebInfo('Số tiền', MoneyFormatter.formatMinor(amountMinor), big: true),
                  const SizedBox(height: 8),
                  _WebInfo('Ngân hàng', _bankName(account)),
                  const SizedBox(height: 8),
                  _WebInfo('Số tài khoản', account.accountNumber, copyable: true),
                  const SizedBox(height: 8),
                  _WebInfo('Chủ tài khoản', account.accountName),
                  const SizedBox(height: 8),
                  _WebInfo('Nội dung', content, copyable: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WebInfo extends StatelessWidget {
  const _WebInfo(this.label, this.value, {this.big = false, this.copyable = false});

  final String label;
  final String value;
  final bool big;
  final bool copyable;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: VTypography.caption.copyWith(
            height: 18 / 12,
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
          ),
        ),
        Row(
          children: [
            Flexible(
              child: Text(
                value,
                style: VTypography.bodyDefaultMono.copyWith(
                  fontSize: big ? 20 : 13, // t5.css:1183-1184
                  height: big ? 28 / 20 : 22 / 13,
                  fontWeight: FontWeight.w600,
                  color: big ? colors.textBrand : colors.textPrimary,
                ),
              ),
            ),
            if (copyable) _CopyButton(label: label, value: value, size: 26, iconSize: 15),
          ],
        ),
      ],
    );
  }
}

/// Khung QR iPhone (← `qrCard`, checkout.js; `.t5coq`, t5.css:1794).
/// [amountMinor] = 0 (Kết hợp chưa nhập phần chuyển khoản) → khung nhắc, không có mã.
class SalesTransferQrCard extends StatelessWidget {
  const SalesTransferQrCard({super.key, required this.amountMinor, required this.content});

  final int amountMinor;
  final String content;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final caption = VTypography.caption.copyWith(height: 16 / 12, color: colors.textSecondary);
    final title = VTypography.bodySmall.copyWith(
      height: 18 / 13,
      fontWeight: FontWeight.w600,
      color: colors.textPrimary,
    );
    return _TransferAccountBuilder(
      builder: (context, account) {
        if (amountMinor <= 0) {
          return _QrFrame(
            muted: true,
            child: Row(
              children: [
                Opacity(
                  opacity: 0.18, // t5.css:1809
                  child: VIcon(icon: VIcons.qrCode, size: 104, color: colors.textPrimary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Mã QR chuyển khoản', style: title),
                      const SizedBox(height: 2),
                      Text(
                        'Nhập số tiền chuyển khoản để tạo mã cho khách quét.',
                        style: caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        final amount = MoneyFormatter.formatMinor(amountMinor);
        return _QrFrame(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  VietQrCode(
                    key: const Key('wgt_transfer_qr'),
                    payload: _payload(account, amountMinor, content),
                    size: 104,
                    borderColor: colors.borderDefault,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Khách quét mã để chuyển khoản', style: title),
                        const SizedBox(height: 2),
                        Text(
                          amount,
                          style: VTypography.headingH3.copyWith(
                            fontSize: 20,
                            height: 26 / 20,
                            fontWeight: FontWeight.w700,
                            color: colors.textBrand,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text('${_bankName(account)} · ${account.accountName}', style: caption),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _CardInfo('Số tài khoản', account.accountNumber),
              _CardInfo('Nội dung', content),
              const SizedBox(height: 6),
              VButton(
                key: const Key('btn_transfer_qr_zoom'),
                label: 'Phóng to mã cho khách quét',
                leading: VIcons.qrCode,
                variant: VButtonVariant.secondary,
                tone: VComponentTone.success,
                fullWidth: true,
                onPressed: () => showVBottomSheet<void>(
                  context: context,
                  title: 'Mã QR chuyển khoản',
                  child: _QrZoom(account: account, amountMinor: amountMinor, content: content),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CardInfo extends StatelessWidget {
  const _CardInfo(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final style = VTypography.bodySmall.copyWith(height: 18 / 13);
    return Container(
      constraints: const BoxConstraints(minHeight: 40), // t5.css:1802
      decoration: BoxDecoration(border: Border(top: BorderSide(color: colors.borderBrand))),
      child: Row(
        children: [
          Text(label, style: style.copyWith(color: colors.textSecondary)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: style.copyWith(fontWeight: FontWeight.w600, color: colors.textPrimary),
            ),
          ),
          const SizedBox(width: 4),
          _CopyButton(label: label, value: value, size: 40, iconSize: 16),
        ],
      ),
    );
  }
}

class _QrZoom extends StatelessWidget {
  const _QrZoom({required this.account, required this.amountMinor, required this.content});

  final PaymentAccount account;
  final int amountMinor;
  final String content;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final screen = MediaQuery.sizeOf(context);
    final size = math.min(math.min(screen.width - 64, screen.height * 0.5), 340.0);
    final secondary = VTypography.bodyDefault.copyWith(color: colors.textSecondary);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(VSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: VietQrCode(
              key: const Key('wgt_transfer_qr_zoom'),
              payload: _payload(account, amountMinor, content),
              size: size,
              borderColor: colors.borderDefault,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            MoneyFormatter.formatMinor(amountMinor),
            textAlign: TextAlign.center,
            style: VTypography.headingH2.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.textBrand,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${_bankName(account)} · ${account.accountNumber}',
            textAlign: TextAlign.center,
            style: secondary,
          ),
          Text(account.accountName, textAlign: TextAlign.center, style: secondary),
          Text('Nội dung: $content', textAlign: TextAlign.center, style: secondary),
          const SizedBox(height: 16),
          VButton(
            label: 'Đóng',
            variant: VButtonVariant.secondary,
            fullWidth: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

class _CopyButton extends StatelessWidget {
  const _CopyButton({
    required this.label,
    required this.value,
    required this.size,
    required this.iconSize,
  });

  final String label;
  final String value;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Sao chép ${label.toLowerCase()}',
      style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
      padding: EdgeInsets.zero,
      constraints: BoxConstraints.tightFor(width: size, height: size),
      icon: VIcon(icon: VIcons.clipboard, size: iconSize, color: context.vColors.textBrand),
      onPressed: () async {
        await Clipboard.setData(ClipboardData(text: value));
        if (!context.mounted) return;
        showSalesToast(
          context,
          title: 'Đã sao chép',
          message: '$label: $value',
          type: VToastType.success,
        );
      },
    );
  }
}

class _QrFrame extends StatelessWidget {
  const _QrFrame({
    required this.child,
    this.muted = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  });

  final Widget child;
  final bool muted;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: muted ? colors.surface : colors.surfaceBrand,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: muted ? colors.borderStrong : colors.borderBrand),
      ),
      child: child,
    );
  }
}

/// Các trạng thái chung: đang tải, chưa cài tài khoản, lỗi, có tài khoản.
class _TransferAccountBuilder extends StatelessWidget {
  const _TransferAccountBuilder({required this.builder});

  final Widget Function(BuildContext context, PaymentAccount account) builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SalesTransferAccountCubit, SalesTransferAccountState>(
      builder: (context, state) {
        final cubit = context.read<SalesTransferAccountCubit>();
        return switch (state.status) {
          SalesTransferAccountStatus.ready => builder(context, state.account!),
          SalesTransferAccountStatus.loading => const VSkeleton(
            height: 132,
            borderRadius: VRadius.card,
            semanticLabel: 'Đang tải tài khoản nhận tiền',
          ),
          SalesTransferAccountStatus.missing => _Notice(
            key: const Key('wgt_transfer_qr_missing'),
            title: 'Chưa có tài khoản nhận tiền',
            message: cubit.canSetUp
                ? 'Thiết lập một lần để tạo mã VietQR cho khách quét.'
                : 'Nhờ chủ cửa hàng thiết lập để hiện mã VietQR cho khách quét.',
            action: cubit.canSetUp ? 'Thiết lập' : null,
            onAction: () async {
              // push (không go): màn Thanh toán giữ đơn đang soạn qua `extra`.
              await context.push<void>('/more/payment-account');
              if (!cubit.isClosed) await cubit.load();
            },
          ),
          SalesTransferAccountStatus.failure => _Notice(
            key: const Key('wgt_transfer_qr_failure'),
            title: 'Không tải được mã QR',
            message: 'Vẫn có thể ghi nhận chuyển khoản như bình thường.',
            action: 'Thử lại',
            onAction: cubit.load,
          ),
        };
      },
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    super.key,
    required this.title,
    required this.message,
    required this.onAction,
    this.action,
  });

  final String title;
  final String message;
  final String? action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return _QrFrame(
      muted: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: VTypography.bodyDefault.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(message, style: VTypography.bodySmall.copyWith(color: colors.textSecondary)),
          if (action != null) ...[
            const SizedBox(height: 10),
            VButton(
              key: const Key('btn_transfer_qr_action'),
              label: action!,
              variant: VButtonVariant.secondary,
              size: VButtonSize.small,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}
