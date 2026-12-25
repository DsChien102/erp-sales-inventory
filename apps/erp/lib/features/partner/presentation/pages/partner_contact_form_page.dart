import 'package:erp/core/router/shell_navigation.dart';
import 'package:erp/core/config/wide_layout.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/partner/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../widgets/contacts/partner_contact_form_fields.dart';
import '../widgets/contacts/partner_contact_form_narrow.dart';
import '../widgets/contacts/partner_contact_form_wide.dart';

class PartnerContactFormPage extends StatefulWidget {
  const PartnerContactFormPage({
    super.key,
    required this.partnerId,
    this.contactId,
    this.contact,
    this.organizationName,
    required this.repository,
  });

  final String partnerId;
  final String? contactId;
  final PartnerContactDto? contact;
  final String? organizationName;
  final PartnerRepository repository;

  @override
  State<PartnerContactFormPage> createState() => _PartnerContactFormPageState();
}

class _PartnerContactFormPageState extends State<PartnerContactFormPage> {
  late final PartnerContactFormCubit _cubit;
  late final PartnerContactFormFields _fields;

  @override
  void initState() {
    super.initState();
    _fields = PartnerContactFormFields(contact: widget.contact);
    _cubit = PartnerContactFormCubit(repository: widget.repository);

    if (widget.contactId != null) {
      _cubit.loadPersonDetail(widget.contactId!);
    }
  }

  @override
  void dispose() {
    _fields.dispose();
    _cubit.close();
    super.dispose();
  }

  void _submit() {
    setState(() {});
    if (!_fields.validateAndFocus()) {
      setState(() {});
      return;
    }

    final fullName = _fields.fullNameController.text;
    final phone = _fields.phoneController.text;
    final email = _fields.emailController.text;
    final contactRole = _fields.selectedRole;
    final isPrimary = _fields.isPrimary;
    final note = _fields.noteController.text;

    if (widget.contactId != null) {
      _cubit.editContact(
        organizationPartnerId: widget.partnerId,
        personPartnerId: widget.contactId!,
        fullName: fullName,
        phone: phone,
        email: email,
        contactRole: contactRole,
        isPrimary: isPrimary,
        note: note,
      );
    } else {
      _cubit.createContact(
        organizationPartnerId: widget.partnerId,
        fullName: fullName,
        phone: phone,
        email: email,
        contactRole: contactRole,
        isPrimary: isPrimary,
        note: note,
      );
    }
  }

  Future<void> _showDuplicate(
    BuildContext context,
    PartnerContactFormState state,
  ) async {
    final level = state.duplicateLevel;
    if (level == null || state.duplicateMatches.isEmpty) return;
    final firstMatch = state.duplicateMatches.first;
    await showPartnerDuplicateSheet(
      context: context,
      level: level,
      matches: state.duplicateMatches,
      onBack: () {
        Navigator.of(context).pop();
        _cubit.dismissDuplicate();
      },
      onOpenExisting: () {
        Navigator.of(context).pop();
        openShellLocation(context, '/partner/${firstMatch.partnerId}');
      },
      onContinue: level == PartnerDuplicateMatchLevel.possible
          ? () {
              Navigator.of(context).pop();
              if (mounted) {
                _cubit.createContact(
                  organizationPartnerId: widget.partnerId,
                  fullName: _fields.fullNameController.text,
                  phone: _fields.phoneController.text,
                  email: _fields.emailController.text,
                  contactRole: _fields.selectedRole,
                  isPrimary: _fields.isPrimary,
                  note: _fields.noteController.text,
                  ignoreDuplicate: true,
                );
              }
            }
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.contactId != null;

    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<PartnerContactFormCubit, PartnerContactFormState>(
        listener: (context, state) {
          if (state.status == PartnerContactFormStatus.initial &&
              state.personDetail != null) {
            setState(() {
              _fields.applyContactIfEmpty(widget.contact, state.personDetail);
            });
          }
          if (state.status == PartnerContactFormStatus.success) {
            // Pop first — toast on this route is cleared when the page disposes.
            if (context.canPop()) {
              context.pop(true);
            } else {
              context.go('/partner/${widget.partnerId}/contacts');
            }
          }
          if (state.status == PartnerContactFormStatus.duplicate) {
            _showDuplicate(context, state);
          }
        },
        builder: (context, state) {
          final isLoading = state.status == PartnerContactFormStatus.loadingPersonDetail;
          final isSubmitting = state.status == PartnerContactFormStatus.submitting;

          if (isWideLayout(context)) {
            return KeyedSubtree(
              key: const Key('wgt_contact_form'),
              child: PartnerContactFormWide(
                isEdit: isEdit,
                organizationName: widget.organizationName,
                isLoading: isLoading,
                isSubmitting: isSubmitting,
                errorMessage: state.errorMessage,
                fields: _fields,
                onChanged: () => setState(() {}),
                onSave: _submit,
                onCancel: () => context.pop(),
              ),
            );
          }

          return KeyedSubtree(
            key: const Key('wgt_contact_form'),
            child: PartnerContactFormNarrow(
              isEdit: isEdit,
              organizationName: widget.organizationName,
              isLoading: isLoading,
              isSubmitting: isSubmitting,
              errorMessage: state.errorMessage,
              fields: _fields,
              onChanged: () => setState(() {}),
              onSave: _submit,
              onCancel: () => context.pop(),
            ),
          );
        },
      ),
    );
  }
}
