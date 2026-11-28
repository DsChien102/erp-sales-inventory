import 'package:erp/core/di/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/partner_repository.dart';
import '../logic/partner_list_cubit.dart';

/// Shell khu KH & NCC: giữ một [PartnerListCubit] cho cả danh sách và hồ sơ.
///
/// Quyền `partner.view` được kiểm ở builder của `ShellRoute` trong `app_router.dart`;
/// shell này chỉ dựng khi đã có quyền.
class PartnerAreaShell extends StatelessWidget {
  const PartnerAreaShell({
    super.key,
    required this.child,
    this.repository,
    this.cubit,
  });

  final Widget child;
  final PartnerRepository? repository;

  /// Chỉ cho test: dùng cubit có sẵn, shell không tạo và không tải.
  final PartnerListCubit? cubit;

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(
        value: cubit!,
        child: child,
      );
    }
    return BlocProvider(
      create: (_) => PartnerListCubit(
        repository: repository ?? getIt<PartnerRepository>(),
      )..fetchPartners(),
      child: child,
    );
  }
}
