import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/vietqr/vietqr_banks.dart';
import 'package:erp/core/vietqr/vietqr_payload.dart';
import 'package:flutter/material.dart';

/// Hộp (web) / sheet (iPhone) chọn ngân hàng, có tìm không dấu.
Future<VietQrBank?> showBankPicker(BuildContext context, {String? selectedBin}) {
  return showVAdaptiveSheet<VietQrBank>(
    context: context,
    title: 'Chọn ngân hàng',
    child: _BankPicker(selectedBin: selectedBin),
  );
}

class _BankPicker extends StatefulWidget {
  const _BankPicker({this.selectedBin});

  final String? selectedBin;

  @override
  State<_BankPicker> createState() => _BankPickerState();
}

class _BankPickerState extends State<_BankPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final needle = stripVietnamese(_query).toLowerCase().trim();
    final banks = needle.isEmpty
        ? vietQrBanks
        : [
            for (final bank in vietQrBanks)
              if (stripVietnamese('${bank.shortName} ${bank.name}').toLowerCase().contains(needle))
                bank,
          ];
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.6,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(VSpacing.space4),
            child: VSearchBar(
              key: const Key('input_bank_search'),
              hintText: 'Tìm ngân hàng',
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: banks.isEmpty
                ? Center(
                    child: VText('Không tìm thấy ngân hàng', color: colors.textSecondary),
                  )
                : Material(
                    color: Colors.transparent,
                    child: ListView.builder(
                      itemCount: banks.length,
                      itemBuilder: (context, index) {
                        final bank = banks[index];
                        return ListTile(
                          key: Key('row_bank_${bank.bin}'),
                          title: Text(
                            bank.shortName,
                            style: VTypography.bodyDefault.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            bank.name,
                            style: VTypography.bodySmall.copyWith(color: colors.textSecondary),
                          ),
                          trailing: bank.bin == widget.selectedBin
                              ? VIcon(icon: VIcons.check, size: 20, color: colors.textBrand)
                              : null,
                          onTap: () => Navigator.of(context).pop(bank),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
