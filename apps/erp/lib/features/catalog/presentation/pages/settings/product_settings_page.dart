import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/config/wide_layout.dart';
import '../../widgets/settings/settings_widgets.dart';
import '../../widgets/settings/store_price_rule_web_body.dart';

/// SP-14 Cài đặt sản phẩm (Q5, Q6):
/// - Web (≥ 840): hiển thị luôn nội dung mục 0 (SP-18 Khung giá cửa hàng).
/// - iPhone (< 840): danh sách một khối 2 dòng "Cài đặt sản phẩm".
class ProductSettingsPage extends StatelessWidget {
  const ProductSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (isWideLayout(context)) {
      return const StorePriceRuleWebBody();
    }

    return VPageScaffold(
      title: 'Cài đặt sản phẩm',
      showBackButton: true,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SettingsRowBlock(
            dividerIndent: 62, // t2.css:1393
            children: [
              SettingsRow(
                icon: VIcons.tag,
                title: 'Giá sàn & Giá niêm yết',
                subtitle: 'Khung giá mặc định khi định giá sản phẩm',
                onTap: () => context.push('/more/product-settings/store-price-rule'),
              ),
              SettingsRow(
                icon: VIcons.listView,
                title: 'Nhóm & trường thông tin',
                subtitle: 'Thông tin bổ sung cho sản phẩm',
                onTap: () => context.push('/more/product-settings/custom-fields'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
