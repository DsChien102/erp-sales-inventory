import 'package:flutter/material.dart';

/// Trạng thái biểu mẫu của màn đơn vị — State trang giữ (một State cho hộp web và trang iPhone,
/// nên kéo cửa sổ không mất chữ đang gõ). Thân (`UnitsWebBody` / `UnitsNarrowBody`) chỉ đọc + gọi.
class UnitsFormController {
  UnitsFormController({
    required this.baseUnit,
    required this.convName,
    required this.convRate,
    required this.onStartBase,
    required this.onCancelBase,
    required this.onSaveBase,
    required this.onStartAdd,
    required this.onCancelAdd,
    required this.onSubmitAdd,
    required this.onChangedInput,
  });

  final TextEditingController baseUnit;
  final TextEditingController convName;
  final TextEditingController convRate;

  bool editingBase = false;
  bool adding = false;

  final VoidCallback onStartBase;
  final VoidCallback onCancelBase;
  final VoidCallback onSaveBase;
  final VoidCallback onStartAdd;
  final VoidCallback onCancelAdd;
  final VoidCallback onSubmitAdd;

  /// Ô tên đơn vị đổi chữ (chọn từ gợi ý hoặc gõ) → trang dựng lại.
  final VoidCallback onChangedInput;
}
