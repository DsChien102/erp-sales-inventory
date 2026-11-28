import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/widgets/profile_block/profile_block.dart';
import 'package:erp/core/widgets/profile_block/profile_block_tag.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/logic/supplier_program/supplier_program_rules.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_row_below.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SupplierProgramsSection extends StatefulWidget {
  final String partnerId;
  final ProfileBlockLayout layout;

  const SupplierProgramsSection({
    super.key,
    required this.partnerId,
    this.layout = ProfileBlockLayout.narrow,
  });

  @override
  State<SupplierProgramsSection> createState() =>
      _SupplierProgramsSectionState();
}

class _SupplierProgramsSectionState extends State<SupplierProgramsSection> {
  bool _loading = true;
  bool _hasError = false;
  List<ProgramRow> _programs = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant SupplierProgramsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.partnerId != widget.partnerId) {
      _load();
    }
  }

  Future<void> _load() async {
    if (!getIt.isRegistered<SupplierProgramRepository>()) {
      setState(() {
        _programs = const [];
        _loading = false;
      });
      return;
    }
    setState(() {
      _loading = true;
      _hasError = false;
    });
    try {
      final all = await getIt<SupplierProgramRepository>().list();
      final effective = all
          .where(
            (r) =>
                r.supplierId == widget.partnerId &&
                (r.status == ProgramStatus.active ||
                    r.status == ProgramStatus.reached),
          )
          .toList();
      if (!mounted) return;
      setState(() {
        _programs = effective;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _loading = false;
      });
    }
  }

  ProfileBlockTone _toneFor(ProgramStatus status) => switch (status) {
        ProgramStatus.active => ProfileBlockTone.info,
        ProgramStatus.reached => ProfileBlockTone.warning,
        ProgramStatus.recorded || ProgramStatus.ended => ProfileBlockTone.success,
      };

  @override
  Widget build(BuildContext context) {
    if (!getIt.isRegistered<SupplierProgramRepository>()) {
      return const SizedBox.shrink();
    }
    final colors = context.vColors;
    final isNarrow = widget.layout == ProfileBlockLayout.narrow;

    Widget body;
    if (_loading) {
      body = Padding(
        padding: EdgeInsets.all(isNarrow ? VSpacing.space4 : 0),
        child: const VSkeleton(height: 44, width: double.infinity),
      );
    } else if (_hasError) {
      body = Padding(
        padding: EdgeInsets.all(isNarrow ? VSpacing.space4 : 0),
        child: Row(
          children: [
            Expanded(
              child: VText(
                'Không tải được chương trình ưu đãi.',
                variant: VTextVariant.bodySmall,
                color: colors.textSecondary,
              ),
            ),
            VButton(
              label: 'Thử lại',
              variant: VButtonVariant.tertiary,
              onPressed: _load,
            ),
          ],
        ),
      );
    } else if (_programs.isEmpty) {
      body = Padding(
        padding: EdgeInsets.all(isNarrow ? VSpacing.space4 : 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            VText(
              'Chưa có chương trình đang chạy.',
              variant: VTextVariant.bodySmall,
              color: colors.textSecondary,
            ),
            const SizedBox(height: VSpacing.space2),
            VButton(
              label: 'Tạo chương trình',
              variant: VButtonVariant.tertiary,
              leading: VIcons.add,
              onPressed: () async {
                await context.push(
                  '/warehouse/supplier-programs/new?supplierId=${widget.partnerId}',
                );
                if (mounted) _load();
              },
            ),
          ],
        ),
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < _programs.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: colors.borderDefault),
            InkWell(
              onTap: () async {
                await context.push(
                  '/warehouse/supplier-programs/${_programs[i].id}',
                );
                if (mounted) _load();
              },
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isNarrow ? VSpacing.space4 : 0,
                  vertical: isNarrow ? 12 : 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _programs[i].name,
                                style: VTypography.bodyDefault.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                programKindShort(_programs[i].kind),
                                style: VTypography.bodySmall.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: VSpacing.space2),
                        ProfileBlockTag(
                          label: programStatusLabel(_programs[i].status),
                          tone: _toneFor(_programs[i].status),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ProgramRowBelow(_programs[i]),
                  ],
                ),
              ),
            ),
          ],
        ],
      );
    }

    return ProfileBlock(
      layout: widget.layout,
      title: 'Chương trình ưu đãi',
      icon: VIcons.tag,
      trailing: ProfileBlockLink(
        label: 'Xem tất cả',
        onTap: () async {
          await context.push(
            '/warehouse/supplier-programs?supplierId=${widget.partnerId}',
          );
          if (mounted) _load();
        },
      ),
      child: body,
    );
  }
}
