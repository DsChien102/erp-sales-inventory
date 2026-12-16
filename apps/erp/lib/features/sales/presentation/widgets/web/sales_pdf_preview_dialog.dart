import 'dart:typed_data';

import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

/// Khung hộp xem trước PDF 900px dùng chung cho phiếu bán (F4) và phiếu đổi/trả (F8 Q18).
///
/// Bọc `ScaffoldMessenger` + `Scaffold(transparent)` riêng bên trong hộp để toast
/// lỗi nổi trên hộp 900 thay vì nằm dưới lớp nền mờ.
Future<void> showSalesPdfPreviewDialog(
  BuildContext context, {
  required String title,
  required List<(String, String)> meta,
  required Future<Uint8List> Function() bytes,
  required String fileName,
  required Future<void> Function(BuildContext dialogContext) onPrint,
  required Future<void> Function(BuildContext dialogContext) onShare,
  String? note,
  String errorMessage = 'Không tải được phiếu để xem trước.',
  WidgetBuilder? preview,
  VoidCallback? onRetry,
  Key? dialogKey,
  Key? closeKey,
  Key? printKey,
  Key? shareKey,
  bool buttonsEnabled = true,
  Listenable? listenable,
  bool Function()? isBusy,
}) {
  return showDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierColor: VColors.neutral900.withValues(alpha: 0.48),
    builder: (dialogContext) => _SalesPdfPreviewDialog(
      key: dialogKey,
      title: title,
      meta: meta,
      bytes: bytes,
      fileName: fileName,
      onPrint: onPrint,
      onShare: onShare,
      note: note,
      errorMessage: errorMessage,
      preview: preview,
      onRetry: onRetry,
      closeKey: closeKey,
      printKey: printKey,
      shareKey: shareKey,
      buttonsEnabled: buttonsEnabled,
      listenable: listenable,
      isBusy: isBusy,
    ),
  );
}

class _SalesPdfPreviewDialog extends StatefulWidget {
  const _SalesPdfPreviewDialog({
    super.key,
    required this.title,
    required this.meta,
    required this.bytes,
    required this.fileName,
    required this.onPrint,
    required this.onShare,
    this.note,
    required this.errorMessage,
    this.preview,
    this.onRetry,
    this.closeKey,
    this.printKey,
    this.shareKey,
    required this.buttonsEnabled,
    this.listenable,
    this.isBusy,
  });

  final String title;
  final List<(String, String)> meta;
  final Future<Uint8List> Function() bytes;
  final String fileName;
  final Future<void> Function(BuildContext dialogContext) onPrint;
  final Future<void> Function(BuildContext dialogContext) onShare;
  final String? note;
  final String errorMessage;
  final WidgetBuilder? preview;
  final VoidCallback? onRetry;
  final Key? closeKey;
  final Key? printKey;
  final Key? shareKey;
  final bool buttonsEnabled;
  final Listenable? listenable;
  final bool Function()? isBusy;

  @override
  State<_SalesPdfPreviewDialog> createState() => _SalesPdfPreviewDialogState();
}

class _SalesPdfPreviewDialogState extends State<_SalesPdfPreviewDialog> {
  Future<Uint8List>? _future;
  bool _ready = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    widget.listenable?.addListener(_onListenable);
    if (widget.preview == null) {
      _load();
    } else {
      _ready = true;
    }
  }

  @override
  void dispose() {
    widget.listenable?.removeListener(_onListenable);
    super.dispose();
  }

  void _onListenable() {
    if (mounted) setState(() {});
  }

  void _load() {
    setState(() {
      _ready = false;
      _hasError = false;
      final future = widget.bytes();
      _future = future;
      future.then(
        (_) {
          if (mounted && identical(_future, future)) {
            setState(() {
              _ready = true;
              _hasError = false;
            });
          }
        },
        onError: (Object _) {
          if (mounted && identical(_future, future)) {
            setState(() {
              _ready = false;
              _hasError = true;
            });
          }
        },
      );
    });
  }

  void _retry() {
    widget.onRetry?.call();
    _load();
  }

  Widget _buildLeft(BuildContext context) {
    final colors = context.vColors;
    if (widget.preview != null) {
      return widget.preview!(context);
    }
    if (_hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.errorMessage,
                textAlign: TextAlign.center,
                style: VTypography.bodyDefault.copyWith(
                  fontWeight: FontWeight.w400,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              VButton(
                label: 'Thử lại',
                tone: VComponentTone.success,
                onPressed: _retry,
              ),
            ],
          ),
        ),
      );
    }
    final future = _future;
    if (future == null) return const SizedBox.shrink();
    return PdfPreview(
      build: (_) => future,
      allowPrinting: false,
      allowSharing: false,
      canChangePageFormat: false,
      canChangeOrientation: false,
      canDebug: false,
      useActions: false,
      pdfFileName: widget.fileName,
      scrollViewDecoration: const BoxDecoration(color: VColors.neutral150),
      loadingWidget: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(strokeWidth: 3, color: colors.success),
            ),
            const SizedBox(height: 8),
            Text(
              'Đang tạo bản xem trước PDF...',
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w400,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      onError: (_, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.errorMessage,
                textAlign: TextAlign.center,
                style: VTypography.bodyDefault.copyWith(
                  fontWeight: FontWeight.w400,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              VButton(
                label: 'Thử lại',
                tone: VComponentTone.success,
                onPressed: _retry,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final busy = widget.isBusy?.call() ?? false;
    final enabled = widget.buttonsEnabled && _ready && !_hasError && !busy;

    return ScaffoldMessenger(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: false,
        body: Builder(
          builder: (innerContext) => Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 900, // t5.css:1240
                maxHeight: screenHeight * 0.92, // t5.css:1240
              ),
              child: SizedBox(
                width: 900,
                height: screenHeight * 0.92,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(VRadius.sheet), // t5.css:1240
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      boxShadow: [
                        BoxShadow(
                          color: VColors.neutral900.withValues(alpha: 0.16), // t5.css:1240
                          blurRadius: 32,
                          offset: const Offset(0, 16),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: Container(
                            color: VColors.neutral150, // t5.css:1243
                            padding: const EdgeInsets.all(24),
                            child: _buildLeft(innerContext),
                          ),
                        ),
                        Container(
                          width: 280, // t5.css:1248
                          padding: const EdgeInsets.fromLTRB(20, 16, 16, 20), // t5.css:1248
                          decoration: BoxDecoration(
                            color: colors.surface,
                            border: Border(
                              left: BorderSide(color: colors.borderDefault),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      widget.title,
                                      style: VTypography.headingH3.copyWith(
                                        height: 26 / 18, // t5.css:1250
                                        fontWeight: FontWeight.w700,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    key: widget.closeKey,
                                    tooltip: 'Đóng',
                                    onPressed: () => Navigator.of(context).pop(),
                                    icon: VIcon(
                                      icon: VIcons.close,
                                      size: 20,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16), // t5.css:1248
                              for (var i = 0; i < widget.meta.length; i++) ...[
                                if (i > 0) const SizedBox(height: 10), // t5.css:1251
                                _MetaItem(
                                  label: widget.meta[i].$1,
                                  value: widget.meta[i].$2,
                                ),
                              ],
                              const Spacer(),
                              SizedBox(
                                height: 44, // t5.css:1255
                                child: VButton(
                                  key: widget.printKey,
                                  label: 'In phiếu',
                                  leading: VIcons.printer,
                                  tone: VComponentTone.success,
                                  fullWidth: true,
                                  enabled: enabled,
                                  onPressed: enabled ? () => widget.onPrint(innerContext) : null,
                                ),
                              ),
                              const SizedBox(height: 8), // t5.css:1254
                              SizedBox(
                                height: 44,
                                child: VButton(
                                  key: widget.shareKey,
                                  label: 'Chia sẻ phiếu',
                                  leading: VIcons.share2,
                                  variant: VButtonVariant.secondary,
                                  fullWidth: true,
                                  enabled: enabled,
                                  onPressed: enabled ? () => widget.onShare(innerContext) : null,
                                ),
                              ),
                              if (widget.note != null) ...[
                                const SizedBox(height: 16),
                                Text(
                                  widget.note!,
                                  style: VTypography.caption.copyWith(
                                    height: 18 / 12, // t5.css:1257
                                    color: colors.textMuted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: VTypography.caption.copyWith(
            height: 18 / 12, // t5.css:1252
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
          ),
        ),
        Text(
          value,
          style: VTypography.bodyDefault.copyWith(
            height: 22 / 14, // t5.css:1253
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
      ],
    );
  }
}
