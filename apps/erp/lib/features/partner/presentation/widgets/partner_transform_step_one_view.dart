import 'package:erp/core/config/wide_layout.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:flutter/material.dart';

import 'form/partner_save_summary.dart';
import 'partner_transform_blocking_banner.dart';
import 'partner_transform_organization_form.dart';
import 'partner_transform_step_one_validator.dart';
import 'transform/partner_transform_narrow.dart';
import 'transform/partner_transform_wide.dart';

class PartnerTransformStepOneView extends StatefulWidget {
  const PartnerTransformStepOneView({
    super.key,
    required this.partner,
    required this.onCancel,
    required this.onContinue,
    this.initialValue,
    this.serverFieldErrors = const {},
  });

  final PartnerDetailDto partner;
  final VoidCallback onCancel;
  final ValueChanged<OrganizationProfileInput> onContinue;
  final OrganizationProfileInput? initialValue;
  final Map<String, String> serverFieldErrors;

  @override
  State<PartnerTransformStepOneView> createState() =>
      _PartnerTransformStepOneViewState();
}

class _PartnerTransformStepOneViewState
    extends State<PartnerTransformStepOneView> {
  OrganizationType? _organizationType;
  late String _organizationName;
  late String _shortName;
  late String _internationalName;
  late String _phone;
  late String _email;
  late String _taxCode;
  bool _attemptedContinue = false;
  Map<String, String> _errors = const {};
  late Map<String, String> _serverErrors;

  bool get _showBlockingBanner =>
      _attemptedContinue && _errors.isNotEmpty && _serverErrors.isEmpty;

  Map<String, String> get _displayErrors => {
    ...(_attemptedContinue ? _errors : const <String, String>{}),
    ..._serverErrors,
  };

  @override
  void initState() {
    super.initState();
    final initial = widget.initialValue;
    _organizationType = initial?.organizationType;
    _organizationName = initial?.organizationName ?? '';
    _shortName = initial?.shortName ?? '';
    _internationalName = initial?.intlName ?? '';
    _phone = initial?.phone ?? '';
    _email = initial?.email ?? '';
    _taxCode = initial?.taxCode ?? '';
    _serverErrors = Map<String, String>.from(widget.serverFieldErrors);
  }

  @override
  void didUpdateWidget(covariant PartnerTransformStepOneView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_mapEquals(oldWidget.serverFieldErrors, widget.serverFieldErrors)) {
      _serverErrors = Map<String, String>.from(widget.serverFieldErrors);
    }
  }

  @override
  Widget build(BuildContext context) {
    final person = widget.partner.personProfile;
    assert(person != null, 'Transform step one requires a person profile');

    final isWide = isWideLayout(context);
    final errors = _displayErrors;
    final banner = _showBlockingBanner
        ? const PartnerTransformBlockingBanner()
        : null;

    final form = PartnerTransformOrganizationForm(
      organizationType: _organizationType,
      organizationName: _organizationName,
      shortName: _shortName,
      internationalName: _internationalName,
      phone: _phone,
      email: _email,
      taxCode: _taxCode,
      errors: errors,
      useGrid: isWide,
      onOrganizationTypeChanged: (value) {
        setState(() {
          _organizationType = value;
          _refreshErrors();
        });
      },
      onOrganizationNameChanged: (value) {
        setState(() {
          _organizationName = value;
          _serverErrors.remove('organizationName');
          _refreshErrors();
        });
      },
      onShortNameChanged: (value) => setState(() => _shortName = value),
      onInternationalNameChanged: (value) =>
          setState(() => _internationalName = value),
      onPhoneChanged: (value) {
        setState(() {
          _phone = value;
          _serverErrors.remove('phone');
          _refreshErrors();
        });
      },
      onEmailChanged: (value) {
        setState(() {
          _email = value;
          _serverErrors.remove('email');
          _refreshErrors();
        });
      },
      onTaxCodeChanged: (value) {
        setState(() {
          _taxCode = value;
          _serverErrors.remove('taxCode');
          _refreshErrors();
        });
      },
    );

    if (isWide) {
      return PartnerTransformStepOneWide(
        person: person!,
        form: form,
        blockingBanner: banner,
        checks: [
          PartnerSaveCheck(
            'Loại tổ chức',
            _organizationType != null && errors['organizationType'] == null,
          ),
          PartnerSaveCheck(
            'Tên tổ chức',
            _organizationName.trim().isNotEmpty &&
                errors['organizationName'] == null,
          ),
          PartnerSaveCheck(
            'SĐT tổ chức',
            _phone.trim().isNotEmpty && errors['phone'] == null,
          ),
        ],
        canContinue: !_showBlockingBanner,
        onCancel: widget.onCancel,
        onContinue: _handleContinue,
      );
    }

    final missing = <String>[
      if (_organizationType == null) 'loại tổ chức',
      if (_organizationName.trim().isEmpty) 'tên tổ chức',
      if (_phone.trim().isEmpty) 'SĐT tổ chức',
    ];
    final needText = missing.isNotEmpty
        ? 'Cần có để tiếp tục: ${missing.join(', ')}'
        : null;

    return PartnerTransformStepOneNarrow(
      person: person!,
      form: form,
      blockingBanner: banner,
      needText: needText,
      canContinue: !_showBlockingBanner,
      onCancel: widget.onCancel,
      onContinue: _handleContinue,
    );
  }

  void _refreshErrors() {
    if (!_attemptedContinue) return;
    _errors = PartnerTransformStepOneValidator.validate(
      organizationType: _organizationType,
      organizationName: _organizationName,
      phone: _phone,
      email: _email,
      taxCode: _taxCode,
    );
  }

  void _handleContinue() {
    final errors = PartnerTransformStepOneValidator.validate(
      organizationType: _organizationType,
      organizationName: _organizationName,
      phone: _phone,
      email: _email,
      taxCode: _taxCode,
    );
    if (errors.isNotEmpty) {
      setState(() {
        _attemptedContinue = true;
        _errors = errors;
      });
      return;
    }

    widget.onContinue(
      OrganizationProfileInput(
        organizationType: _organizationType!,
        organizationName: _organizationName.trim(),
        shortName: _nullIfBlank(_shortName),
        intlName: _nullIfBlank(_internationalName),
        phone: _phone.trim(),
        email: _nullIfBlank(_email),
        taxCode: _nullIfBlank(_taxCode),
      ),
    );
  }

  String? _nullIfBlank(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  bool _mapEquals(Map<String, String> a, Map<String, String> b) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }
}
