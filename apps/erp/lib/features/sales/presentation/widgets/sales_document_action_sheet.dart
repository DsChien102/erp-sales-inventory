import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Shared view / print / share options for sales document sheets (`.t5ra`, Q24).
final class SalesDocumentActionSheetCopy {
  const SalesDocumentActionSheetCopy({
    required this.title,
    this.subtitle,
    required this.semanticLabel,
    required this.viewTitle,
    required this.viewSubtitle,
    required this.printTitle,
    required this.printSubtitle,
    required this.shareTitle,
    required this.shareSubtitle,
    required this.viewKey,
    required this.printKey,
    required this.shareKey,
  });

  final String title;
  final String? subtitle;
  final String semanticLabel;
  final String viewTitle;
  final String viewSubtitle;
  final String printTitle;
  final String printSubtitle;
  final String shareTitle;
  final String shareSubtitle;
  final Key viewKey;
  final Key printKey;
  final Key shareKey;
}

Future<T?> showSalesDocumentActionSheet<T>({
  required BuildContext context,
  required SalesDocumentActionSheetCopy copy,
  required T view,
  required T print,
  required T share,
}) {
  return showVBottomSheet<T>(
    context: context,
    semanticLabel: copy.semanticLabel,
    child: _SalesDocumentActionSheetBody<T>(
      copy: copy,
      view: view,
      print: print,
      share: share,
    ),
  );
}

class _SalesDocumentActionSheetBody<T> extends StatelessWidget {
  const _SalesDocumentActionSheetBody({
    required this.copy,
    required this.view,
    required this.print,
    required this.share,
  });

  final SalesDocumentActionSheetCopy copy;
  final T view;
  final T print;
  final T share;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final subtitle = copy.subtitle?.trim();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), // t5.css:1334
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            copy.title,
            style: TextStyle(
              fontSize: 20, // t5.css:1336
              height: 26 / 20,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          if (subtitle != null && subtitle.isNotEmpty) ...[
            const SizedBox(height: 2), // t5.css:1337
            Text(
              subtitle,
              style: VTypography.bodySmall.copyWith(
                height: 18 / 13,
                color: colors.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
          const SizedBox(height: 14), // t5.css:1338
          Container(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(VRadius.card),
              border: Border.all(color: colors.borderDefault),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _DocumentActionTile(
                  key: copy.viewKey,
                  icon: VIcons.visibility,
                  title: copy.viewTitle,
                  subtitle: copy.viewSubtitle,
                  onTap: () => Navigator.of(context).pop(view),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 58), // t5.css:1340
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: colors.borderDefault,
                  ),
                ),
                _DocumentActionTile(
                  key: copy.printKey,
                  icon: VIcons.printer,
                  title: copy.printTitle,
                  subtitle: copy.printSubtitle,
                  onTap: () => Navigator.of(context).pop(print),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 58),
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: colors.borderDefault,
                  ),
                ),
                _DocumentActionTile(
                  key: copy.shareKey,
                  icon: VIcons.share2,
                  title: copy.shareTitle,
                  subtitle: copy.shareSubtitle,
                  onTap: () => Navigator.of(context).pop(share),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentActionTile extends StatelessWidget {
  const _DocumentActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final VIcons icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60), // t5.css:1339
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 12, 8), // t5.css:1339
          child: Row(
            children: [
              Container(
                width: 32, // t5.css:1341
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.surfaceBrand,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: VIcon(
                  icon: icon,
                  size: 18,
                  color: colors.textBrand,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15, // t5.css:1343
                        height: 20 / 15,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: VTypography.caption.copyWith(
                        fontWeight: FontWeight.w400, // .t5ra-row small (t5.css)
                        height: 16 / 12,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              VIcon(
                icon: VIcons.chevronRight,
                size: 18, // t5.css:1345
                color: colors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
