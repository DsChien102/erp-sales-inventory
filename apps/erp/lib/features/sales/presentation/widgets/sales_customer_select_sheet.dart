import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_compose_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/shared/sales_customer_picker_cubit.dart';
import '../bloc/shared/sales_customer_picker_state.dart';
import '../models/shared/sales_customer_selection.dart';
import '../support/sales_external_lookups.dart';
import 'sales_customer_picker_body.dart';
import 'sales_customer_picker_card.dart';
import 'sales_customer_picker_search_bar.dart';
import 'web/sales_form_dialog_frame.dart';

Future<SalesCustomerSelection?> showSalesCustomerSelectSheet(
  BuildContext context, {
  required SalesCustomerSearchFn searchCustomers,
  String? selectedPartnerId,
  bool selectedWalkIn = true,
  VoidCallback? onCreateCustomer,
}) {
  final wide = composeUsesWebLayout(MediaQuery.sizeOf(context));
  if (wide) {
    return showDialog<SalesCustomerSelection>(
      context: context,
      useRootNavigator: true,
      barrierColor: VColors.neutral900.withValues(alpha: 0.48),
      builder: (dialogContext) => Semantics(
        label: 'Chọn khách hàng',
        scopesRoute: true,
        explicitChildNodes: true,
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.all(16),
          child: _SalesCustomerSelectSheet(
            wide: true,
            searchCustomers: searchCustomers,
            selectedPartnerId: selectedPartnerId,
            selectedWalkIn: selectedWalkIn,
            onCreateCustomer: onCreateCustomer,
          ),
        ),
      ),
    );
  }

  return showVBottomSheet<SalesCustomerSelection>(
    context: context,
    child: _SalesCustomerSelectSheet(
      wide: false,
      searchCustomers: searchCustomers,
      selectedPartnerId: selectedPartnerId,
      selectedWalkIn: selectedWalkIn,
      onCreateCustomer: onCreateCustomer,
    ),
  );
}

class _SalesCustomerSelectSheet extends StatefulWidget {
  const _SalesCustomerSelectSheet({
    required this.wide,
    required this.searchCustomers,
    this.selectedPartnerId,
    this.selectedWalkIn = true,
    this.onCreateCustomer,
  });

  final bool wide;
  final SalesCustomerSearchFn searchCustomers;
  final String? selectedPartnerId;
  final bool selectedWalkIn;
  final VoidCallback? onCreateCustomer;

  @override
  State<_SalesCustomerSelectSheet> createState() =>
      _SalesCustomerSelectSheetState();
}

class _SalesCustomerSelectSheetState extends State<_SalesCustomerSelectSheet> {
  late final SalesCustomerPickerCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = SalesCustomerPickerCubit(searchCustomers: widget.searchCustomers);
    _cubit.loadInitial();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  void _selectWalkIn() {
    Navigator.of(context).pop(SalesCustomerSelection.walkIn());
  }

  void _selectCustomer(SalesCustomerListItemVm item) {
    if (item.isBlocked) return;
    Navigator.of(context).pop(item.toSelection());
  }

  void _openCreateCustomer() {
    Navigator.of(context).pop();
    widget.onCreateCustomer?.call();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<SalesCustomerPickerCubit, SalesCustomerPickerState>(
        builder: (context, state) {
          if (widget.wide) {
            return _buildWide(context, state);
          }
          return _buildNarrow(context, state);
        },
      ),
    );
  }

  Widget _buildWide(BuildContext context, SalesCustomerPickerState state) {
    final colors = context.vColors;
    return SalesFormDialogFrame(
      key: const Key('wgt_sg04_customer_dialog'),
      width: 560, // t5.css:1029
      height: 620, // t5.css:1029
      title: 'Chọn khách hàng',
      onClose: () => Navigator.of(context).pop(),
      closeKey: const Key('btn_sg04_close'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 12), // t5.css:1035
            child: SalesCustomerPickerSearchBar(
              onSearch: _cubit.search,
              filled: false,
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8), // t5.css:1038
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SalesCustomerPickerCard(
                    key: const Key('card_sg04_walk_in'),
                    title: 'Khách lẻ',
                    subtitle: 'Không phát sinh công nợ',
                    wide: true,
                    walkIn: true,
                    selected: widget.selectedWalkIn,
                    onTap: _selectWalkIn,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ), // t5.css:1054
                    child: Divider(
                      height: 1,
                      thickness: 1,
                      color: colors.borderDefault,
                    ),
                  ),
                  SalesCustomerPickerBody(
                    state: state,
                    wide: true,
                    selectedPartnerId: widget.selectedPartnerId,
                    onTapCustomer: _selectCustomer,
                    onRetry: () => _cubit.search(state.query),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      footer: Row(
        children: [
          Expanded(
            child: Text(
              'Bấm một khách để chọn',
              style: VTypography.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
          if (widget.onCreateCustomer != null) ...[
            const SizedBox(width: 8), // t5.css:1055
            SizedBox(
              height: 40, // t5.css:1057
              child: OutlinedButton.icon(
                key: const Key('btn_sg04_open_create_customer_sheet'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.textBrand,
                  side: BorderSide(color: colors.borderBrand),
                  backgroundColor: colors.surface,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(VRadius.button),
                  ),
                ),
                onPressed: _openCreateCustomer,
                icon: VIcon(
                  icon: VIcons.personAdd,
                  size: 18, // t5.css:1059
                  color: colors.textBrand,
                ),
                label: Text(
                  'Tạo nhanh khách hàng',
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textBrand,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNarrow(BuildContext context, SalesCustomerPickerState state) {
    final colors = context.vColors;
    final media = MediaQuery.of(context);
    final screenH = media.size.height;
    final bottomInset = media.viewInsets.bottom;
    final topSafe = media.viewPadding.top;
    final capByFraction = screenH * 0.95 - 20 - bottomInset;
    final capByTop = screenH - bottomInset - topSafe - 12 - 20;
    final cap = capByFraction < capByTop ? capByFraction : capByTop;
    final preferred = screenH * 0.72;
    final sheetH = (preferred < cap ? preferred : cap).clamp(0.0, screenH);

    return SizedBox(
      height: sheetH,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 8, 4), // t5.css:1670
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Chọn khách hàng',
                    style: VTypography.headingH3.copyWith(
                      height: 26 / 18, // t5.css:1671
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                if (widget.onCreateCustomer != null)
                  TextButton.icon(
                    key: const Key('btn_sg04_open_create_customer_sheet'),
                    style: TextButton.styleFrom(
                      foregroundColor: colors.textBrand,
                      minimumSize: const Size(0, 44), // t5.css:1672
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    onPressed: _openCreateCustomer,
                    icon: VIcon(
                      icon: VIcons.personAdd,
                      size: 18, // t5.css:1673
                      color: colors.textBrand,
                    ),
                    label: Text(
                      'Tạo nhanh',
                      style: VTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.textBrand,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), // t5.css:1674
            child: SalesCustomerPickerSearchBar(
              onSearch: _cubit.search,
              filled: true,
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16), // t5.css:1677
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius:
                          BorderRadius.circular(VRadius.card), // t5.css:1681
                      border: Border.all(color: colors.borderDefault),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(VRadius.card),
                      child: SalesCustomerPickerCard(
                        key: const Key('card_sg04_walk_in'),
                        title: 'Khách lẻ',
                        subtitle: 'Không phát sinh công nợ',
                        wide: false,
                        walkIn: true,
                        selected: widget.selectedWalkIn,
                        onTap: _selectWalkIn,
                      ),
                    ),
                  ),
                  SalesCustomerPickerBody(
                    state: state,
                    wide: false,
                    selectedPartnerId: widget.selectedPartnerId,
                    onTapCustomer: _selectCustomer,
                    onRetry: () => _cubit.search(state.query),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
