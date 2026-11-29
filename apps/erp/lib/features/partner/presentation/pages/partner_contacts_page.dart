import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/config/wide_layout.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/partner/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../widgets/contacts/partner_contact_form_args.dart';
import '../widgets/contacts/partner_contact_select_dialog.dart';
import '../widgets/contacts/partner_contacts_narrow.dart';
import '../widgets/contacts/partner_contacts_wide.dart';

class PartnerContactsPage extends StatefulWidget {
  const PartnerContactsPage({
    super.key,
    required this.partnerId,
    required this.repository,
  });

  final String partnerId;
  final PartnerRepository repository;

  @override
  State<PartnerContactsPage> createState() => _PartnerContactsPageState();
}

class _PartnerContactsPageState extends State<PartnerContactsPage> {
  late final PartnerContactsCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = PartnerContactsCubit(
      repository: widget.repository,
    )..loadContacts(widget.partnerId);
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  /// Thao tác vừa rồi lỗi: toast lỗi do [BlocListener] hiện, không hiện toast thành công.
  bool get _lastActionFailed {
    final state = _cubit.state;
    return state is PartnerContactsLoaded && state.actionError != null;
  }

  String? get _organizationName {
    final state = _cubit.state;
    return state is PartnerContactsLoaded ? state.organization.displayName : null;
  }

  Future<void> _openContactForm({
    required String path,
    PartnerContactDto? contact,
    required bool isEdit,
  }) async {
    final result = await context.push<Object?>(
      path,
      extra: PartnerContactFormArgs(
        contact: contact,
        organizationName: _organizationName,
      ),
    );
    if (!mounted) return;
    await _cubit.loadContacts(widget.partnerId);
    if (!mounted) return;
    if (result == true) {
      VToast.show(
        context,
        title: 'Thành công',
        message: isEdit ? 'Cập nhật người liên hệ thành công' : 'Thêm người liên hệ thành công',
        type: VToastType.success,
      );
    }
  }

  Future<void> _createNewContact() => _openContactForm(
    path: '/partner/${widget.partnerId}/contacts/new',
    isEdit: false,
  );

  Future<void> _selectExistingContacts() async {
    final loaded = _cubit.state is PartnerContactsLoaded
        ? (_cubit.state as PartnerContactsLoaded).organization
        : null;
    final excludeIds = loaded?.contacts.map((c) => c.personPartnerId).toList() ?? <String>[];
    final ids = await showPartnerContactSelect(
      context,
      organizationId: widget.partnerId,
      repository: widget.repository,
      organizationName: loaded?.displayName,
      excludePersonPartnerIds: excludeIds,
    );
    if (!mounted || ids == null || ids.isEmpty) return;
    await _cubit.addExistingContacts(ids);
    if (!mounted || _lastActionFailed) return;
    VToast.show(
      context,
      title: 'Thành công',
      message: 'Thêm người liên hệ thành công',
      type: VToastType.success,
    );
  }

  Future<void> _showAddMethodSheet() async {
    final method = await showPartnerContactAddMethodSheet(context);
    if (!mounted || method == null) return;

    switch (method) {
      case AddContactMethod.createNew:
        await _createNewContact();
      case AddContactMethod.selectExisting:
        await _selectExistingContacts();
    }
  }

  Future<void> _showActionSheet(PartnerContactDto contact) async {
    final action = await showPartnerContactActionSheet(
      context,
      contact: contact,
    );
    if (!mounted || action == null) return;

    switch (action) {
      case PartnerContactAction.edit:
        await _editContact(contact);
      case PartnerContactAction.setPrimary:
        await _confirmChangePrimary(contact);
      case PartnerContactAction.remove:
        await _confirmRemove(contact);
    }
  }

  Future<void> _editContact(PartnerContactDto contact) => _openContactForm(
    path: '/partner/${widget.partnerId}/contacts/${contact.personPartnerId}/edit',
    contact: contact,
    isEdit: true,
  );

  Future<void> _confirmChangePrimary(PartnerContactDto contact) async {
    final state = _cubit.state;
    if (state is! PartnerContactsLoaded) return;

    final currentPrimary = state.organization.contacts.firstWhere(
      (c) => c.isPrimary,
      orElse: () => contact,
    );

    final confirmed = await showPartnerChangePrimary(
      context,
      from: currentPrimary.displayName,
      to: contact.displayName,
    );
    if (confirmed != true || !mounted) return;
    await _cubit.setPrimaryContact(contact.personPartnerId);
    if (!mounted || _lastActionFailed) return;
    VToast.show(
      context,
      title: 'Thành công',
      message: 'Đã đặt người liên hệ chính',
      type: VToastType.success,
    );
  }

  Future<void> _confirmRemove(PartnerContactDto contact) async {
    final confirmed = await showPartnerRemoveContact(context);
    if (confirmed != true || !mounted) return;
    await _cubit.removeContact(contact.personPartnerId);
    if (!mounted || _lastActionFailed) return;
    VToast.show(
      context,
      title: 'Thành công',
      message: 'Đã gỡ người liên hệ',
      type: VToastType.success,
    );
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/partner/${widget.partnerId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<PartnerContactsCubit, PartnerContactsState>(
        listenWhen: (prev, curr) =>
            curr is PartnerContactsLoaded &&
            curr.actionError != null &&
            curr.actionError != (prev is PartnerContactsLoaded ? prev.actionError : null),
        listener: (context, state) {
          VToast.show(
            context,
            title: 'Không thành công',
            message: (state as PartnerContactsLoaded).actionError!,
            type: VToastType.danger,
          );
        },
        child: BlocBuilder<PartnerContactsCubit, PartnerContactsState>(
          builder: (context, state) {
            final isLoading =
                state is PartnerContactsLoading || state is PartnerContactsInitial;
            final isError = state is PartnerContactsError;
            final loaded = state is PartnerContactsLoaded ? state : null;

            if (isWideLayout(context)) {
              return PartnerContactsWide(
                organization: loaded?.organization,
                isLoading: isLoading,
                isNoPermission: isError && state.isNoPermission,
                errorMessage: isError ? state.message : null,
                allContacts: loaded?.organization.contacts ?? const [],
                filteredContacts: loaded?.filteredContacts ?? const [],
                searchQuery: loaded?.searchQuery ?? '',
                onBack: _goBack,
                onSearch: _cubit.searchContacts,
                onCreateNew: _createNewContact,
                onSelectExisting: _selectExistingContacts,
                onEditContact: _editContact,
                onSetPrimary: _confirmChangePrimary,
                onRemoveContact: _confirmRemove,
              );
            }

            return PartnerContactsNarrow(
              organizationName: loaded?.organization.displayName,
              isLoading: isLoading,
              isNoPermission: isError && state.isNoPermission,
              errorMessage: isError ? state.message : null,
              allContacts: loaded?.organization.contacts ?? const [],
              filteredContacts: loaded?.filteredContacts ?? const [],
              searchQuery: loaded?.searchQuery ?? '',
              onBack: _goBack,
              onSearch: _cubit.searchContacts,
              onAddContact: _showAddMethodSheet,
              onContactTap: _showActionSheet,
            );
          },
        ),
      ),
    );
  }
}
