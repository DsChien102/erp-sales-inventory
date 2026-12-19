import 'package:erp/core/config/wide_layout.dart';
import 'dart:typed_data';

import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

/// Khung trang xem trước PDF trên iPhone dùng chung cho SG-16 phiếu bán (F4) và
/// SG-16 phiếu đổi/trả (F8 Q17) — ← `.t5rp-*` (`t5.css:1877-1891`).
class SalesPdfPreviewScaffold extends StatefulWidget {
  const SalesPdfPreviewScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.bytes,
    required this.fileName,
    this.onShare,
    this.onPrint,
    this.preview,
    this.bodyOverride,
    this.showBottomBar = true,
    this.pageKey,
    this.shareKey,
    this.printKey,
    this.backKey,
    this.onBack,
    this.buttonsEnabled = true,
    this.leadingWidth = 48,
    this.subtitleFontWeight = FontWeight.w400,
  });

  final String title;
  final String? subtitle;
  final Future<Uint8List> Function() bytes;
  final String fileName;
  final VoidCallback? onShare;
  final VoidCallback? onPrint;
  final WidgetBuilder? preview;
  final Widget? bodyOverride;
  final bool showBottomBar;
  final Key? pageKey;
  final Key? shareKey;
  final Key? printKey;
  final Key? backKey;
  final VoidCallback? onBack;
  final bool buttonsEnabled;
  final double leadingWidth;
  final FontWeight subtitleFontWeight;

  @override
  State<SalesPdfPreviewScaffold> createState() => _SalesPdfPreviewScaffoldState();
}

class _SalesPdfPreviewScaffoldState extends State<SalesPdfPreviewScaffold> {
  Future<Uint8List>? _pdfFuture;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    if (widget.bodyOverride == null) {
      _initFuture();
    }
  }

  @override
  void didUpdateWidget(covariant SalesPdfPreviewScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.bodyOverride == null && oldWidget.bodyOverride != null) {
      _initFuture();
    }
  }

  void _initFuture() {
    final future = widget.bytes();
    _pdfFuture = future;
    future.whenComplete(() {
      if (mounted && identical(_pdfFuture, future) && !_ready) {
        setState(() => _ready = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final subtitle = widget.subtitle;
    final enabled =
        widget.buttonsEnabled &&
        widget.bodyOverride == null &&
        (_ready || widget.preview != null);

    final body = widget.bodyOverride ??
        (widget.preview != null
            ? widget.preview!(context)
            : PdfPreview(
                build: (_) => _pdfFuture!,
                pdfFileName: widget.fileName,
                useActions: false,
                scrollViewDecoration: const BoxDecoration(color: VColors.neutral100),
                canChangeOrientation: false,
                canChangePageFormat: false,
                maxPageWidth: 700,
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
              ));

    return Scaffold(
      key: widget.pageKey,
      backgroundColor: VColors.neutral100, // t5.css:1877
      appBar: AppBar(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 56, // t5.css:1880
        titleSpacing: 0,
        leadingWidth: widget.leadingWidth, // t5.css:1881
        automaticallyImplyLeading: false,
        leading: hidesBackButton(context) ? null : IconButton(
          key: widget.backKey,
          tooltip: 'Quay lại',
          onPressed: widget.onBack ?? () => Navigator.of(context).maybePop(),
          icon: VIcon(icon: VIcons.chevronLeft, color: colors.textPrimary),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.title,
              style: VTypography.headingH4.copyWith(
                fontSize: 17, // t5.css:1882
                height: 22 / 17,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            if (subtitle != null && subtitle.isNotEmpty)
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VTypography.caption.copyWith(
                  height: 16 / 12, // t5.css:1883
                  fontWeight: widget.subtitleFontWeight, // Global Constraints: .t5rp-t span
                  color: colors.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: colors.borderDefault),
        ),
      ),
      body: body,
      bottomNavigationBar: widget.showBottomBar
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(top: BorderSide(color: colors.borderDefault)),
              ),
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.fromLTRB(16, 12, 16, 12), // t5.css:1887
                child: Row(
                  children: [
                    Expanded(
                      flex: 10, // tỉ lệ 1 : 1.6 (t5.css:1887)
                      child: SizedBox(
                        height: 48, // t5.css:1889
                        child: VButton(
                          key: widget.shareKey,
                          label: 'Chia sẻ',
                          leading: VIcons.share2,
                          variant: VButtonVariant.secondary,
                          fullWidth: true,
                          enabled: enabled && widget.onShare != null,
                          onPressed: enabled ? widget.onShare : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8), // t5.css:1887
                    Expanded(
                      flex: 16,
                      child: SizedBox(
                        height: 48,
                        child: VButton(
                          key: widget.printKey,
                          label: 'In phiếu',
                          leading: VIcons.printer,
                          tone: VComponentTone.success,
                          fullWidth: true,
                          enabled: enabled && widget.onPrint != null,
                          onPressed: enabled ? widget.onPrint : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}
