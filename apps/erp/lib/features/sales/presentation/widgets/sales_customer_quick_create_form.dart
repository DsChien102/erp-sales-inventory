import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/validation/tax_code_input_formatter.dart';
import 'package:flutter/material.dart';

import 'common/sales_pill_segment.dart';

enum QuickCustomerType { person, organization }

/// Thân biểu mẫu tạo nhanh khách hàng (SG-04) cho cả iPhone (`.t5qm`) và web (`.t5qc`).
class SalesCustomerQuickCreateForm extends StatelessWidget {
  const SalesCustomerQuickCreateForm({
    super.key,
    required this.wide,
    required this.type,
    required this.onTypeChanged,
    required this.nameController,
    required this.phoneController,
    required this.taxCodeController,
    required this.addressController,
    required this.nameError,
    required this.phoneError,
    required this.operationError,
    required this.moreOpen,
    required this.onToggleMore,
    required this.onNameChanged,
    required this.onPhoneChanged,
    required this.submitting,
  });

  final bool wide;
  final QuickCustomerType type;
  final ValueChanged<QuickCustomerType> onTypeChanged;
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController taxCodeController;
  final TextEditingController addressController;
  final String? nameError;
  final String? phoneError;
  final String? operationError;
  final bool moreOpen;
  final VoidCallback onToggleMore;
  final VoidCallback onNameChanged;
  final VoidCallback onPhoneChanged;
  final bool submitting;

  @override
  Widget build(BuildContext context) {
    if (wide) {
      return _buildWide(context);
    }
    return _buildNarrow(context);
  }

  Widget _buildWide(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 20,
      ), // t5.css:1075
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VField(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const VFieldLabel('Loại khách hàng', isRequired: true),
                const SizedBox(height: 6),
                SalesPillSegment(
                  key: const Key('segment_sg04_quick_type'),
                  style: SalesPillSegmentStyle.outlined,
                  expand: false,
                  selectedIndex: type == QuickCustomerType.person ? 0 : 1,
                  onChanged: submitting
                      ? null
                      : (i) => onTypeChanged(
                            i == 0
                                ? QuickCustomerType.person
                                : QuickCustomerType.organization,
                          ),
                  items: const [
                    SalesPillSegmentItem('Cá nhân', icon: VIcons.person),
                    SalesPillSegmentItem('Tổ chức', icon: VIcons.store),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16), // t5.css:1075
          _nameField(),
          const SizedBox(height: 16), // t5.css:1075
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _phoneField()),
              const SizedBox(width: 16), // t5.css:1077
              Expanded(child: _taxField(showOptionalHint: true)),
            ],
          ),
          const SizedBox(height: 16), // t5.css:1075
          _addressField(minLines: 2, showOptionalHint: true),
          if (operationError != null) ...[
            const SizedBox(height: 16),
            _errorBanner(),
          ],
        ],
      ),
    );
  }

  Widget _buildNarrow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), // t5.css:1702
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SalesPillSegment(
            key: const Key('segment_sg04_quick_type'),
            style: SalesPillSegmentStyle.ios,
            expand: true,
            selectedIndex: type == QuickCustomerType.person ? 0 : 1,
            onChanged: submitting
                ? null
                : (i) => onTypeChanged(
                      i == 0
                          ? QuickCustomerType.person
                          : QuickCustomerType.organization,
                    ),
            items: const [
              SalesPillSegmentItem('Cá nhân'),
              SalesPillSegmentItem('Tổ chức'),
            ],
          ),
          const SizedBox(height: 14), // t5.css:1702
          _nameField(),
          const SizedBox(height: 14), // t5.css:1702
          _phoneField(),
          const SizedBox(height: 14), // t5.css:1702
          _MoreFieldsRow(
            isOpen: moreOpen,
            onTap: onToggleMore,
          ),
          if (moreOpen) ...[
            const SizedBox(height: 14),
            _taxField(showOptionalHint: false),
            const SizedBox(height: 14),
            _addressField(minLines: 3, showOptionalHint: false),
          ],
          if (operationError != null) ...[
            const SizedBox(height: 14),
            _errorBanner(),
          ],
        ],
      ),
    );
  }

  Widget _nameField() {
    return VField(
      invalid: nameError != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const VFieldLabel('Tên khách hàng', isRequired: true),
          VTextField(
            key: const Key('input_sg04_quick_name'),
            controller: nameController,
            hintText: type == QuickCustomerType.person
                ? 'Ví dụ: Nguyễn Văn Bình'
                : 'Ví dụ: Công ty Minh Phát',
            onChanged: (_) => onNameChanged(),
          ),
          if (nameError != null) VFieldError(nameError!),
        ],
      ),
    );
  }

  Widget _phoneField() {
    return VPhoneField(
      key: const Key('input_sg04_quick_phone'),
      controller: phoneController,
      validateOnChanged: false,
      label: 'Số điện thoại',
      isRequired: true,
      hintText: 'Ví dụ: 0988123456',
      errorText: phoneError,
      onChanged: (_) => onPhoneChanged(),
    );
  }

  Widget _taxField({required bool showOptionalHint}) {
    return VField(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const VFieldLabel('Mã số thuế', isRequired: false),
          VTextField(
            controller: taxCodeController,
            hintText: 'Ví dụ: 0101234567',
            keyboardType: TextInputType.number,
            inputFormatters: [TaxCodeInputFormatter()],
          ),
          if (showOptionalHint) const VFieldDescription('Không bắt buộc'),
        ],
      ),
    );
  }

  Widget _addressField({
    required int minLines,
    required bool showOptionalHint,
  }) {
    return VField(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const VFieldLabel('Địa chỉ', isRequired: false),
          VTextArea(
            controller: addressController,
            hintText: 'Ví dụ: 123 Đường ABC, Quận XYZ, TP. HCM',
            minLines: minLines,
          ),
          if (showOptionalHint) const VFieldDescription('Không bắt buộc'),
        ],
      ),
    );
  }

  Widget _errorBanner() {
    return VBanner(
      key: const Key('banner_sg04_quick_create_error'),
      status: VBannerStatus.error,
      title: 'Không thể tạo khách hàng',
      description: operationError!,
    );
  }
}

class _MoreFieldsRow extends StatelessWidget {
  const _MoreFieldsRow({
    required this.isOpen,
    required this.onTap,
  });

  final bool isOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final radius = VRadius.input;

    final inner = Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        key: const Key('btn_sg04_quick_more'),
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48), // t5.css:1706
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                VIcon(
                  icon: VIcons.add,
                  size: 18, // t5.css:1706
                  color: colors.textBrand,
                ),
                const SizedBox(width: 8), // t5.css:1706
                Expanded(
                  child: Text(
                    'Mã số thuế, địa chỉ',
                    style: VTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textBrand,
                    ),
                  ),
                ),
                Text(
                  'Không bắt buộc',
                  style: VTypography.caption.copyWith(
                    color: colors.textMuted,
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedRotation(
                  turns: isOpen ? 0.5 : 0.0, // t5.css:1711
                  duration: const Duration(milliseconds: 200),
                  curve: const Cubic(0.2, 0.8, 0.2, 1),
                  child: VIcon(
                    icon: VIcons.chevronDown,
                    size: 18,
                    color: colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (isOpen) {
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: colors.borderDefault), // t5.css:1710
        ),
        child: inner,
      );
    }

    return CustomPaint(
      painter: _DashedRRectPainter(
        color: colors.borderStrong, // t5.css:1706
        radius: radius,
      ),
      child: inner,
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  const _DashedRRectPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius),
        ),
      );

    const dashWidth = 4.0;
    const dashSpace = 3.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
