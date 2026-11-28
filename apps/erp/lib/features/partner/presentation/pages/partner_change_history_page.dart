import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/config/wide_layout.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/partner/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../shared/partner_narrow_bar.dart';
import '../shared/partner_web_crumb_header.dart';
import '../widgets/partner_change_history_body.dart';

class PartnerChangeHistoryPage extends StatelessWidget {
  const PartnerChangeHistoryPage({
    super.key,
    required this.partnerId,
    required this.partnerName,
    required this.repository,
  });

  final String partnerId;
  final String partnerName;
  final PartnerRepository repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PartnerChangeHistoryCubit(repository: repository)..loadHistory(partnerId),
      child: _PartnerChangeHistoryView(
        partnerId: partnerId,
        partnerName: partnerName,
      ),
    );
  }
}

class _PartnerChangeHistoryView extends StatelessWidget {
  const _PartnerChangeHistoryView({
    required this.partnerId,
    required this.partnerName,
  });

  final String partnerId;
  final String partnerName;

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/partner/$partnerId');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final wide = isWideLayout(context);

    final body = BlocBuilder<PartnerChangeHistoryCubit, PartnerChangeHistoryState>(
      builder: (context, state) => PartnerChangeHistoryBody(
        state: state,
        onRetry: () => context.read<PartnerChangeHistoryCubit>().refresh(partnerId),
        onRefresh: () async {
          await context.read<PartnerChangeHistoryCubit>().loadHistory(partnerId);
        },
      ),
    );

    return Scaffold(
      key: const Key('partner_change_history_page'),
      backgroundColor: colors.background,
      appBar: wide
          ? null
          : PartnerNarrowBar(
              title: 'Lịch sử thao tác',
              subtitle: partnerName,
              onBack: () => _goBack(context),
            ),
      body: wide
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PartnerWebCrumbHeader(
                  crumb: 'Hồ sơ KH & NCC',
                  onCrumb: () => _goBack(context),
                  title: const Text('Lịch sử thao tác'),
                  subtitle: Text(
                    partnerName,
                    style: VTypography.bodySmall.copyWith(color: colors.textSecondary),
                  ),
                ),
                Expanded(child: body),
              ],
            )
          : body,
    );
  }
}
