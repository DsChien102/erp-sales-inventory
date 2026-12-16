import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Khung sheet nền canvas dùng chung (Q7g — `.t7mm` `t7.css:2013-2018`, `t7.css:1695-1700`).
Future<T?> showInventoryCanvasSheet<T>(
  BuildContext context, {
  required String title,
  required String subtitle,
  Widget? subtitleTrailing,
  Widget? footer,
  required Widget child,
}) {
  final colors = context.vColors;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: colors.background, // t7.css:1695, 2013 canvas
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(VRadius.sheet)),
    ),
    builder: (sheetCtx) => ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(sheetCtx).height * 0.95,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12), // t7.css:1696, 2014
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: VTypography.headingH3.copyWith(
                          fontSize: 20, // t7.css:1697, 2015
                          height: 26 / 20,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2), // t7.css:1698, 2016
                      if (subtitleTrailing != null)
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                subtitle,
                                style: VTypography.bodySmall.copyWith(
                                  fontSize: 13, // t7.css:1698, 2016
                                  height: 18 / 13,
                                  fontWeight: FontWeight.w400,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6), // t7.css:2225
                            subtitleTrailing,
                          ],
                        )
                      else
                        Text(
                          subtitle,
                          style: VTypography.bodySmall.copyWith(
                            fontSize: 13, // t7.css:1698, 2016
                            height: 18 / 13,
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Transform.translate(
                  offset: const Offset(8, -4), // t7.css:1699, 2017
                  child: SizedBox(
                    key: const Key('inventory_canvas_sheet_close'),
                    width: 36,
                    height: 36,
                    child: Material(
                      color: VColors.neutral200, // t7.css:1699, 2017
                      shape: const CircleBorder(),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        tooltip: 'Đóng',
                        onPressed: () => Navigator.of(sheetCtx).pop(),
                        icon: VIcon(
                          icon: VIcons.close,
                          size: 18,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: child,
          ),
          if (footer != null)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0), // t7.css:2129, 2212
                child: footer,
              ),
            ),
        ],
      ),
    ),
  );
}
