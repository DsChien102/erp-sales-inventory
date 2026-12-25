import 'package:c45_design_system/design_system.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/widgets/flow/flow_layout.dart';

/// Chữ, biểu tượng và nút chính của màn không có tổ chức, dùng chung hai khổ.
final class NoOrganizationContent {
  const NoOrganizationContent._({
    required this.icon,
    required this.tone,
    required this.title,
    required this.description,
    required this.primaryKey,
    required this.primaryLabel,
    required this.onPrimary,
  });

  /// Chưa được mời, hoặc đã bị loại khỏi tổ chức.
  const NoOrganizationContent.none({required VoidCallback onEnterCode})
    : this._(
        icon: VIcons.apartment,
        tone: FlowIconTone.brand,
        title: 'Bạn chưa thuộc tổ chức nào',
        description:
            'Bạn chưa được cấp quyền truy cập tổ chức nào. Hãy kiểm tra lời mời hoặc liên hệ Chủ cửa hàng.',
        primaryKey: const Key('no_organization_invite'),
        primaryLabel: 'Nhập mã lời mời',
        onPrimary: onEnterCode,
      );

  /// Bị Chủ cửa hàng tạm ngừng; được kích hoạt lại thì "Kiểm tra lại" vào thẳng app.
  factory NoOrganizationContent.suspended({
    required String? tenantName,
    required VoidCallback onRecheck,
  }) {
    final name = tenantName?.trim() ?? '';
    final target = name.isEmpty ? 'tổ chức' : 'tổ chức "$name"';
    return NoOrganizationContent._(
      icon: VIcons.lock,
      tone: FlowIconTone.warning,
      title: 'Bạn đã bị tạm ngừng truy cập',
      description:
          'Chủ cửa hàng đã tạm ngừng quyền truy cập của bạn vào $target. '
          'Hãy liên hệ Chủ cửa hàng để được kích hoạt lại.',
      primaryKey: const Key('no_organization_recheck'),
      primaryLabel: 'Kiểm tra lại',
      onPrimary: onRecheck,
    );
  }

  final VIcons icon;
  final FlowIconTone tone;
  final String title;
  final String description;
  final Key primaryKey;
  final String primaryLabel;
  final VoidCallback onPrimary;
}
