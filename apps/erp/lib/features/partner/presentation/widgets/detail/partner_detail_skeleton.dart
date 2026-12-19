import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/widgets/profile_block/profile_block.dart';
import 'package:flutter/material.dart';

import '../../shared/partner_web_crumb_header.dart';

/// Xương đang tải hồ sơ (Q16): iPhone 1 cột / Web 2 cột.
class PartnerDetailSkeleton extends StatelessWidget {
  const PartnerDetailSkeleton({
    super.key,
    required this.layout,
    required this.onBack,
  });

  final ProfileBlockLayout layout;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    if (layout == ProfileBlockLayout.wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PartnerWebCrumbHeader(
            crumb: 'KH & NCC',
            current: 'Hồ sơ KH & NCC',
            onCrumb: onBack,
            leading: const VSkeleton(height: 56, width: 56, borderRadius: 28),
            title: const VSkeleton(height: 22, width: 280),
            subtitle: const Padding(
              padding: EdgeInsets.only(top: 8),
              child: VSkeleton(height: 14, width: 180),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(32, 24, 32, 32),
              child: Center(
                child: ConstrainedBox(
                  // Cùng bề ngang thân hồ sơ (`partner_detail_wide.dart`).
                  constraints: const BoxConstraints(maxWidth: 1120 - 64),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 15,
                        child: Column(
                          children: [
                            _wideCard(4, first: true),
                            _wideCard(3),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 10,
                        child: Column(
                          children: [
                            _wideCard(2, first: true),
                            _wideCard(2),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(VSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              VSkeleton(height: 56, width: 56, borderRadius: 28),
              SizedBox(width: VSpacing.space4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VSkeleton(height: 18, width: 180),
                    SizedBox(height: 6),
                    VSkeleton(height: 14, width: 120),
                    SizedBox(height: 6),
                    VSkeleton(height: 12, width: 90),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: VSpacing.space4),
          const VSkeleton(height: 68, width: double.infinity, borderRadius: VRadius.card),
          _narrowSec(4),
          _narrowSec(3),
        ],
      ),
    );
  }

  Widget _wideCard(int rows, {bool first = false}) {
    return ProfileBlock(
      layout: ProfileBlockLayout.wide,
      first: first,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const VSkeleton(height: 18, width: 160),
          const SizedBox(height: 16),
          for (var i = 0; i < rows; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            const VSkeleton(height: 14, width: 240),
          ],
        ],
      ),
    );
  }

  Widget _narrowSec(int rows) {
    return ProfileBlock(
      layout: ProfileBlockLayout.narrow,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < rows; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                VSkeleton(height: 12, width: 96),
                VSkeleton(height: 14, width: 140),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
