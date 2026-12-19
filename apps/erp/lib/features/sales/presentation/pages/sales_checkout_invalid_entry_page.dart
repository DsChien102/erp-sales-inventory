import 'package:erp/core/config/wide_layout.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_compose_view.dart';
import 'package:flutter/material.dart';

import '../navigation/sales_typed_routes.dart';
import '../widgets/web/sales_web_panel.dart';
import 'package:erp/core/widgets/web_list/web_list.dart';

/// Safe deep-link / missing-extra state for checkout (`SalesCheckoutRoute`, Q26).
///
/// Does not fabricate lines, totals, store IDs, or customer IDs.
class SalesCheckoutInvalidEntryPage extends StatelessWidget {
  const SalesCheckoutInvalidEntryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final wide = composeUsesWebLayout(MediaQuery.sizeOf(context));

    if (wide) {
      return Scaffold(
        key: const Key('wgt_sg05_invalid_entry'),
        backgroundColor: colors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WebListPageHead(
              dense: true,
              title: 'Thanh toán',
              onBack: () => const SalesComposeRoute().go(context),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(32, 48, 32, 32), // t5.css:1167
                child: Center(
                  child: SizedBox(
                    width: 520, // t5.css:1168
                    child: SalesWebPanel(
                      padding: const EdgeInsets.all(24), // t5.css:1168
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Không thể mở thanh toán từ liên kết này. '
                            'Hãy quay lại tạo đơn và chọn Thanh toán từ đơn đang soạn.',
                            style: VTypography.bodyDefault.copyWith(
                              height: 22 / 14, // t5.css:1169
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 16), // t5.css:1168
                          VButton(
                            key: const Key('btn_sg05_invalid_return_compose'),
                            label: 'Quay lại tạo đơn',
                            tone: VComponentTone.success,
                            onPressed: () => const SalesComposeRoute().go(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      key: const Key('wgt_sg05_invalid_entry'),
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: hidesBackButton(context) ? null : IconButton(
          tooltip: 'Quay lại',
          onPressed: () => const SalesComposeRoute().go(context),
          icon: VIcon(icon: VIcons.chevronLeft, color: colors.textPrimary),
        ),
        title: Text(
          'Thanh toán',
          style: VTypography.headingH3.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.textPrimary,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: colors.borderDefault),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: VEmptyState(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const VEmptyHeader(
                  children: [
                    VEmptyMedia(child: VIcon(icon: VIcons.unplug, size: 32)),
                    VEmptyTitle('Không mở được thanh toán'),
                    VEmptyDescription(
                      'Hãy quay lại tạo đơn và chọn Thanh toán từ đơn đang soạn.',
                    ),
                  ],
                ),
                VEmptyContent(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: VButton(
                      key: const Key('btn_sg05_invalid_return_compose'),
                      label: 'Quay lại tạo đơn',
                      tone: VComponentTone.success,
                      onPressed: () => const SalesComposeRoute().go(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
