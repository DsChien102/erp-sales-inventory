import 'package:erp/features/assistant/data.dart';

import 'ask_assistant_state.dart';

enum AssistantTone { plain, warning, danger }

AssistantTone assistantTone(AssistantStatus status) => switch (status) {
  AssistantStatus.ok || AssistantStatus.troChuyen => AssistantTone.plain,
  AssistantStatus.loi => AssistantTone.danger,
  _ => AssistantTone.warning,
};

bool isNumericKind(ColumnKind kind) =>
    kind == ColumnKind.tien || kind == ColumnKind.so || kind == ColumnKind.phanTram;

bool isDrawable(TableBlock block) => block.columns.isNotEmpty && block.rows.isNotEmpty;

bool canRetryMessage(ChatMessage message) => switch (message) {
  ErrorMessage() => true,
  AssistantMessage(:final reply) => reply.status == AssistantStatus.ban || reply.status == AssistantStatus.loi,
  UserMessage() => false,
};

/// Cột đơn vị tính do máy chủ gửi kèm bảng số lượng bán.
const unitColumnKey = 'dvt';

/// Bảng xếp hạng: tên + một số, có thể kèm cột đơn vị ở giữa.
bool isRankTable(List<TableColumn> columns) =>
    (columns.length == 2 || (columns.length == 3 && columns[1].key == unitColumnKey)) &&
    isNumericKind(columns.last.kind);

/// Cột nổi bên phải = cột SỐ cuối cùng (không tính cột đầu); các cột còn lại trừ cột đầu vào dòng phụ.
({List<TableColumn> middle, TableColumn? end}) listColumns(List<TableColumn> columns) {
  if (columns.length <= 1) return (middle: const [], end: null);
  final rest = columns.sublist(1);
  final lastNum = rest.lastIndexWhere((c) => isNumericKind(c.kind));
  final end = lastNum >= 0 ? rest[lastNum] : null;
  final middle = [for (final c in rest) if (!identical(c, end)) c];
  return (middle: middle, end: end);
}
