import 'package:erp/core/config/wide_layout.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../widgets/dashed_border_container.dart';
import '../../widgets/pcc/product_form_dialog.dart';
import '../../widgets/product_form_bottom_bar.dart';

/// 30 emoji giữ nguyên thứ tự từ prototype `settings.js:114` (Q15).
const kGroupEmojis = <String>[
  '💊',
  '🧴',
  '🩹',
  '🩺',
  '📦',
  '🏷️',
  '📋',
  '🧪',
  '🧬',
  '🏥',
  '🌿',
  '🍃',
  '🌾',
  '🥛',
  '🍼',
  '🦴',
  '🧠',
  '❤️',
  '👁️',
  '🦷',
  '🌡️',
  '⚖️',
  '📏',
  '❄️',
  '☀️',
  '🔒',
  '✨',
  '📝',
  '🎨',
  '🧰',
];

/// Thân hộp thoại Tạo / Sửa nhóm trên web (Q15, Q32).
class UpsertGroupWebBody extends StatelessWidget {
  const UpsertGroupWebBody({
    super.key,
    required this.isCreate,
    required this.nameController,
    required this.selectedEmoji,
    required this.onEmojiSelected,
    required this.isActive,
    required this.onActiveChanged,
    required this.saveEnabled,
    required this.isSaving,
    required this.onCancel,
    required this.onSave,
  });

  final bool isCreate;
  final TextEditingController nameController;
  final String selectedEmoji;
  final ValueChanged<String> onEmojiSelected;
  final bool isActive;
  final ValueChanged<bool> onActiveChanged;
  final bool saveEnabled;
  final bool isSaving;
  final VoidCallback? onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return ProductFormDialog(
      title: isCreate ? 'Tạo nhóm thông tin' : 'Sửa nhóm thông tin',
      groups: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                VField(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const VFieldLabel('Icon'),
                      const SizedBox(height: 6),
                      Semantics(
                        label: 'Biểu tượng đang chọn',
                        child: Container(
                          width: 56,
                          height: 44,
                          decoration: BoxDecoration(
                            color: colors.surface,
                            border: Border.all(color: colors.borderInput),
                            borderRadius: BorderRadius.circular(VRadius.input),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            selectedEmoji,
                            style: const TextStyle(fontSize: 24),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: VField(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const VFieldLabel('Tên nhóm', isRequired: true),
                        const SizedBox(height: 6),
                        VTextField(
                          controller: nameController,
                          hintText: 'Nhập tên nhóm',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Icon sẽ hiển thị trên card nhóm ở màn hình chi tiết sản phẩm và tạo sản phẩm.',
                style: VTypography.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
            Container(
              constraints: const BoxConstraints(maxHeight: 112), // t2.css:1032
              margin: EdgeInsets.only(bottom: isCreate ? 0 : 16),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                border: Border.all(color: colors.borderDefault),
                borderRadius: BorderRadius.circular(VRadius.input),
              ),
              child: GridView.builder(
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 10,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                ),
                itemCount: kGroupEmojis.length,
                itemBuilder: (context, index) {
                  final emoji = kGroupEmojis[index];
                  final selected = emoji == selectedEmoji;
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(VRadius.input),
                      hoverColor: VColors.neutral150,
                      onTap: () => onEmojiSelected(emoji),
                      child: Container(
                        decoration: BoxDecoration(
                          color: selected ? colors.surfaceBrand : Colors.transparent,
                          border: selected ? Border.all(color: colors.primary) : null,
                          borderRadius: BorderRadius.circular(VRadius.input),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (!isCreate) ...[
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Trạng thái hoạt động',
                    style: VTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  VSwitch(
                    value: isActive,
                    onChanged: onActiveChanged,
                  ),
                ],
              ),
            ],
          ],
        ),
      ],
      footer: ProductFormDialogFooter(
        onCancel: onCancel,
        onSave: onSave,
        saveEnabled: saveEnabled,
        isLoading: isSaving,
      ),
    );
  }
}

/// Trang Tạo / Sửa nhóm trên iPhone (Q15, H3, Q32).
class UpsertGroupMobileBody extends StatelessWidget {
  const UpsertGroupMobileBody({
    super.key,
    required this.isCreate,
    required this.nameController,
    required this.selectedEmoji,
    required this.onEmojiSelected,
    required this.isActive,
    required this.onActiveChanged,
    required this.fieldCount,
    required this.requiredFieldCount,
    required this.saveEnabled,
    required this.isSaving,
    required this.onCancel,
    required this.onSave,
  });

  final bool isCreate;
  final TextEditingController nameController;
  final String selectedEmoji;
  final ValueChanged<String> onEmojiSelected;
  final bool isActive;
  final ValueChanged<bool> onActiveChanged;
  final int fieldCount;
  final int requiredFieldCount;
  final bool saveEnabled;
  final bool isSaving;
  final VoidCallback? onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final trimmedName = nameController.text.trim();
    final hasName = trimmedName.isNotEmpty;

    final previewCard = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        border: hasName ? Border.all(color: colors.borderDefault) : null,
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.surfaceBrand,
              border: Border.all(color: colors.borderBrand),
              borderRadius: BorderRadius.circular(10), // t2.css:1443
            ),
            alignment: Alignment.center,
            child: Text(selectedEmoji, style: const TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasName ? trimmedName : 'Tên nhóm',
                  style: TextStyle(
                    fontSize: 15, // t2.css:1445
                    fontWeight: FontWeight.w600,
                    color: hasName ? colors.textPrimary : colors.textMuted,
                  ),
                ),
                Text(
                  '$fieldCount trường · $requiredFieldCount bắt buộc',
                  style: VTypography.caption.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: VPageScaffold(
        title: isCreate ? 'Tạo nhóm thông tin' : 'Sửa nhóm thông tin',
        showBackButton: false,
        leading: hidesBackButton(context) ? null : IconButton(
          icon: VIcon(icon: VIcons.arrowBack, color: colors.textPrimary),
          onPressed: onCancel,
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _sectionLabel('Xem trước', colors),
            const SizedBox(height: 8),
            if (hasName)
              previewCard
            else
              DashedBorderContainer(
                radius: VRadius.card,
                color: colors.borderDefault,
                dashWidth: 4,
                dashSpace: 3,
                child: previewCard,
              ),
            const SizedBox(height: 20),
            _sectionLabel('Icon', colors),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.all(color: colors.borderDefault),
                borderRadius: BorderRadius.circular(VRadius.card),
              ),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  mainAxisExtent: 44,
                ),
                itemCount: kGroupEmojis.length,
                itemBuilder: (context, index) {
                  final emoji = kGroupEmojis[index];
                  final selected = emoji == selectedEmoji;
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onEmojiSelected(emoji),
                    child: Container(
                      decoration: BoxDecoration(
                        color: selected ? colors.surfaceBrand : colors.surface,
                        border: Border.all(
                          color: selected ? colors.primary : colors.borderDefault,
                          width: selected ? 2 : 1, // t2.css:1450
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(emoji, style: const TextStyle(fontSize: 22)),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            VField(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const VFieldLabel('Tên nhóm', isRequired: true),
                  const SizedBox(height: 6),
                  VTextField(
                    controller: nameController,
                    hintText: 'Nhập tên nhóm',
                  ),
                ],
              ),
            ),
            if (!isCreate) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border.all(color: colors.borderDefault),
                  borderRadius: BorderRadius.circular(VRadius.card),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Trạng thái hoạt động',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    VSwitch(
                      value: isActive,
                      onChanged: onActiveChanged,
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
        bottomBar: ProductFormBottomBar(
          onCancel: onCancel,
          isLoading: isSaving,
          saveEnabled: saveEnabled,
          onSave: onSave,
        ),
      ),
    );
  }

  Widget _sectionLabel(String text, VColorScheme colors) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        text,
        style: VTypography.bodySmall.copyWith(
          fontWeight: FontWeight.w700,
          color: colors.textSecondary,
        ),
      ),
    );
  }
}
