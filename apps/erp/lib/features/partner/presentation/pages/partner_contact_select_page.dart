import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/partner/logic/partner_contact_select_cubit.dart';
import 'package:erp/features/partner/logic/partner_contact_select_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../widgets/contacts/partner_contact_select_narrow.dart';

class PartnerContactSelectPage extends StatefulWidget {
  const PartnerContactSelectPage({
    super.key,
    required this.partnerId,
    required this.repository,
    this.excludePersonPartnerIds = const [],
    this.organizationName,
  });

  final String partnerId;
  final PartnerRepository repository;
  final List<String> excludePersonPartnerIds;
  final String? organizationName;

  @override
  State<PartnerContactSelectPage> createState() =>
      _PartnerContactSelectPageState();
}

class _PartnerContactSelectPageState extends State<PartnerContactSelectPage> {
  late final PartnerContactSelectCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = PartnerContactSelectCubit(
      repository: widget.repository,
      excludePersonPartnerIds: widget.excludePersonPartnerIds,
    )..load();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/partner/${widget.partnerId}/contacts');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PartnerContactSelectCubit, PartnerContactSelectState>(
      bloc: _cubit,
      builder: (context, state) {
        return PartnerContactSelectNarrow(
          organizationName: widget.organizationName,
          state: state,
          onBack: _goBack,
          onSearch: _cubit.load,
          onRetry: _cubit.retry,
          onToggle: _cubit.toggle,
          onSubmit: () {
            final selected = state.items
                .where((i) => state.selectedIds.contains(i.partnerId))
                .map(
                  (i) => {
                    'personPartnerId': i.partnerId,
                    'displayName': i.displayName,
                  },
                )
                .toList(growable: false);
            context.pop(selected);
          },
        );
      },
    );
  }
}
