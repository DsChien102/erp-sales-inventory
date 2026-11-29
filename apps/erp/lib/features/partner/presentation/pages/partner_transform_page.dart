import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/config/wide_layout.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/partner/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../shared/partner_narrow_bar.dart';
import '../shared/partner_web_crumb_header.dart';

class PartnerTransformPage extends StatelessWidget {
  const PartnerTransformPage({
    super.key,
    required this.partner,
    required this.repository,
    this.initialBlocked,
  });

  final PartnerDetailDto partner;
  final PartnerRepository repository;
  final PartnerTransformBlockedKind? initialBlocked;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PartnerTransformCubit(
        repository: repository,
      ),
      child: _PartnerTransformView(
        partner: partner,
        initialBlocked: initialBlocked,
      ),
    );
  }
}

class _PartnerTransformView extends StatefulWidget {
  const _PartnerTransformView({
    required this.partner,
    this.initialBlocked,
  });

  final PartnerDetailDto partner;
  final PartnerTransformBlockedKind? initialBlocked;

  @override
  State<_PartnerTransformView> createState() => _PartnerTransformViewState();
}

class _PartnerTransformViewState extends State<_PartnerTransformView> {
  OrganizationProfileInput? _draft;
  var _currentStep = 1;
  PartnerTransformBlockedKind? _blocked;
  String? _previewError;
  Map<String, String> _serverFieldErrors = const {};

  @override
  void initState() {
    super.initState();
    _blocked = widget.initialBlocked;
  }

  String _rolesLabel(List<PartnerRoleType> roles) {
    final isCustomer = roles.contains(PartnerRoleType.customer);
    final isSupplier = roles.contains(PartnerRoleType.supplier);
    if (isCustomer && isSupplier) return 'KH & NCC';
    if (isSupplier) return 'Nhà cung cấp';
    return 'Khách hàng';
  }

  @override
  Widget build(BuildContext context) {
    final blocked = _blocked;
    final colors = context.vColors;
    final isWide = isWideLayout(context);
    final title = blocked != null
        ? 'Chuyển thành tổ chức'
        : (_currentStep == 1 ? 'Chuyển thành tổ chức' : 'Xem trước chuyển đổi');
    final isSubmitting = context.watch<PartnerTransformCubit>().state.isSubmitting;

    return MultiBlocListener(
      listeners: [
        BlocListener<PartnerTransformCubit, PartnerTransformSubmitState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: (context, state) {
            if (state.status == PartnerTransformSubmitStatus.success) {
              if (context.canPop()) {
                context.pop(true);
              } else {
                context.go('/partner/${widget.partner.partnerId}');
              }
              return;
            }
            if (state.status == PartnerTransformSubmitStatus.blocked && state.blocked != null) {
              setState(() {
                _blocked = state.blocked;
                _previewError = null;
                _serverFieldErrors = const {};
              });
              return;
            }
            if (state.status == PartnerTransformSubmitStatus.duplicate) {
              setState(() {
                _currentStep = 1;
                _previewError = null;
                _serverFieldErrors = state.fieldErrors.isNotEmpty
                    ? Map<String, String>.from(state.fieldErrors)
                    : {
                        'phone': PartnerTransformCubit.duplicatePhoneMessage,
                      };
              });
              return;
            }
            if (state.status == PartnerTransformSubmitStatus.failure) {
              setState(() {
                _currentStep = 2;
                _previewError =
                    state.generalError ?? 'Không thể chuyển đổi hồ sơ. Vui lòng thử lại.';
                _serverFieldErrors = const {};
              });
            }
          },
        ),
      ],
      child: PopScope(
        canPop: blocked != null || _currentStep == 1,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          _goToStepOne();
        },
        child: Scaffold(
          key: const Key('wgt_e01_u06_fr01_01'),
          backgroundColor: colors.background,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isWide)
                PartnerWebCrumbHeader(
                  crumb: 'Hồ sơ KH & NCC',
                  onCrumb: isSubmitting ? () {} : _onAppBarBack,
                  title: Text(title),
                  subtitle: Text(
                    '${widget.partner.displayName} · Cá nhân • ${_rolesLabel(widget.partner.roles)}',
                  ),
                )
              else
                PartnerNarrowBar(
                  title: title,
                  subtitle: widget.partner.displayName,
                  onBack: isSubmitting ? null : _onAppBarBack,
                  backKey: const Key('transform_app_bar_back'),
                ),
              Expanded(
                child: blocked != null
                    ? PartnerTransformBlockedState(
                        kind: blocked,
                        onActionPressed: () => _onBlockedAction(blocked),
                      )
                    : _currentStep == 1
                    ? PartnerTransformStepOneView(
                        partner: widget.partner,
                        initialValue: _draft,
                        serverFieldErrors: _serverFieldErrors,
                        onCancel: () => context.pop(),
                        onContinue: (value) {
                          setState(() {
                            _draft = value;
                            _currentStep = 2;
                            _previewError = null;
                            _serverFieldErrors = const {};
                          });
                        },
                      )
                    : PartnerTransformPreviewView(
                        partner: widget.partner,
                        organization: _draft!,
                        errorMessage: _previewError,
                        isSubmitting: isSubmitting,
                        onBack: _goToStepOne,
                        onContinue: _showConfirmation,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _goToStepOne() {
    setState(() {
      _currentStep = 1;
      _previewError = null;
    });
  }

  void _onAppBarBack() {
    if (_blocked == null && _currentStep == 2) {
      _goToStepOne();
      return;
    }
    context.pop();
  }

  void _onBlockedAction(PartnerTransformBlockedKind kind) {
    switch (kind) {
      case PartnerTransformBlockedKind.noPermission:
        context.pop();
      case PartnerTransformBlockedKind.staleData:
        context.read<PartnerTransformCubit>().clearBlocked();
        setState(() {
          _blocked = null;
          _currentStep = 1;
        });
    }
  }

  Future<void> _showConfirmation() {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => PartnerTransformConfirmationDialog(
        onBack: () => Navigator.of(dialogContext).pop(),
        onConfirm: () {
          Navigator.of(dialogContext).pop();
          final draft = _draft;
          if (draft == null) return;
          setState(() {
            _previewError = null;
            _serverFieldErrors = const {};
          });
          context.read<PartnerTransformCubit>().confirmTransform(
            partnerId: widget.partner.partnerId,
            expectedVersion: widget.partner.expectedVersion,
            organizationProfile: draft,
          );
        },
      ),
    );
  }
}
