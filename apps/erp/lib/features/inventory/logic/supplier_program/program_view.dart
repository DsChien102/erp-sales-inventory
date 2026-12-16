import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_detail_state.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_form_state.dart';
import 'package:erp/features/inventory/logic/supplier_program/supplier_program_rules.dart';

enum ProgramRowActionTarget { detail, rebate }

typedef ProgramRowAction = ({
  String label,
  VButtonVariant variant,
  ProgramRowActionTarget target,
});

enum ProgramPrimary { edit, recordRebate }

extension ProgramPrimaryLabel on ProgramPrimary {
  String get label => switch (this) {
        ProgramPrimary.edit => 'Sửa',
        ProgramPrimary.recordRebate => 'Ghi nhận chiết khấu',
      };
}

enum ProgramHeroLineKind { active, reached, other }

typedef ProgramHeroLine = ({
  ProgramHeroLineKind kind,
  String prefix,
  String highlight,
  String suffix,
  String text,
});

class ProgramReceiptRow {
  final DateTime createdAt;
  final String dateText;
  final num paidQty;
  final int amountVnd;

  const ProgramReceiptRow({
    required this.createdAt,
    required this.dateText,
    required this.paidQty,
    required this.amountVnd,
  });
}

String programListSubtitle(int n) =>
    '$n chương trình · chiết khấu và ưu đãi từ nhà cung cấp';

({String start, String end}) programTimeCell(ProgramRow r) => (
      start: formatDateDdMmYyyy(r.startedOn),
      end: r.endedAt != null
          ? 'đến ${formatDateDdMmYyyy(r.endedAt!)}'
          : 'không thời hạn',
    );

ProgramRowAction programRowAction(ProgramRow r) =>
    r.status == ProgramStatus.reached
        ? (
            label: 'Ghi nhận',
            variant: VButtonVariant.secondary,
            target: ProgramRowActionTarget.rebate,
          )
        : (
            label: 'Xem',
            variant: VButtonVariant.tertiary,
            target: ProgramRowActionTarget.detail,
          );

String programHeadSubtitle(ProgramDetail d) {
  final r = d.row;
  final endDate = r.endedAt ?? d.endedAt;
  final base =
      '${r.supplierName} · ${programKindShort(r.kind)} · từ ${formatDateDdMmYyyy(r.startedOn)}';
  if (r.status == ProgramStatus.ended && endDate != null) {
    return '$base đến ${formatDateDdMmYyyy(endDate)}';
  }
  return base;
}

String programHeroWhen(ProgramDetail d) {
  final r = d.row;
  final endDate = r.endedAt ?? d.endedAt;
  final base =
      '${programKindShort(r.kind)} · từ ${formatDateDdMmYyyy(r.startedOn)}';
  if (r.status == ProgramStatus.ended && endDate != null) {
    return '$base · đến ${formatDateDdMmYyyy(endDate)}';
  }
  return base;
}

String rebateProgressLine(ProgramDetail d) {
  final r = d.row;
  final target = r.targetQty ?? 0;
  final left = target - r.progressQty;
  final pct = formatPercent(r.rebatePercent ?? 0);
  final uom = (r.commonUom != null && r.commonUom!.trim().isNotEmpty)
      ? ' ${r.commonUom!.trim()}'
      : '';
  if (left > 0) {
    return 'còn ${formatProgramQuantity(left)}$uom để đạt mốc $pct%';
  }
  if (left == 0) {
    return 'đã đạt mốc · chiết khấu $pct%';
  }
  return 'vượt mốc ${formatProgramQuantity(-left)}$uom · chiết khấu $pct%';
}

int rebatePercentDone(ProgramDetail d) {
  final target = d.row.targetQty ?? 0;
  if (target <= 0) return 0;
  return ((d.row.progressQty / target) * 100).round();
}

ProgramHeroLine heroLine(ProgramDetail d) {
  final r = d.row;
  final uom = (r.commonUom != null && r.commonUom!.trim().isNotEmpty)
      ? ' ${r.commonUom!.trim()}'
      : '';
  if (r.status == ProgramStatus.active) {
    final left = (r.targetQty ?? 0) - r.progressQty;
    final pct = formatPercent(r.rebatePercent ?? 0);
    return (
      kind: ProgramHeroLineKind.active,
      prefix: 'Còn ',
      highlight: '${formatProgramQuantity(left > 0 ? left : 0)}$uom',
      suffix: ' để đạt mốc · giảm $pct% tổng tiền mua',
      text: '',
    );
  }
  if (r.status == ProgramStatus.reached) {
    return (
      kind: ProgramHeroLineKind.reached,
      prefix: '',
      highlight: '',
      suffix: '',
      text: 'Đã đạt mốc, chờ ghi nhận chiết khấu',
    );
  }
  return (
    kind: ProgramHeroLineKind.other,
    prefix: '',
    highlight: '',
    suffix: '',
    text: programSummary(r),
  );
}

({bool canEnd, ProgramPrimary? primary}) programActions(ProgramDetailState s) {
  final status = s.data?.row.status;
  final canEnd = s.canEnd;
  ProgramPrimary? primary;
  if (canEnd && status == ProgramStatus.reached) {
    primary = ProgramPrimary.recordRebate;
  } else if (s.canEdit) {
    primary = ProgramPrimary.edit;
  }
  return (canEnd: canEnd, primary: primary);
}

/// Gộp các dòng phiếu có cùng thời điểm tạo (cùng một giao dịch ghi phiếu — B9).
List<ProgramReceiptRow> programReceiptRows(List<ProgramReceipt> receipts) {
  final groups = <DateTime, ({num qty, int amount})>{};
  final order = <DateTime>[];
  for (final r in receipts) {
    final key = r.createdAt;
    if (!groups.containsKey(key)) {
      order.add(key);
      groups[key] = (qty: r.paidQty, amount: r.purchaseAmountVnd);
    } else {
      final prev = groups[key]!;
      groups[key] = (
        qty: prev.qty + r.paidQty,
        amount: prev.amount + r.purchaseAmountVnd,
      );
    }
  }
  return [
    for (final k in order)
      ProgramReceiptRow(
        createdAt: k,
        dateText: formatDateDdMmYyyy(k),
        paidQty: groups[k]!.qty,
        amountVnd: groups[k]!.amount,
      ),
  ];
}

String receiptRowText(ProgramReceiptRow row, String? uom) {
  final u = (uom != null && uom.trim().isNotEmpty) ? ' ${uom.trim()}' : '';
  return '${formatProgramQuantity(row.paidQty)}$u · ${vnd(row.amountVnd)}';
}

List<(String, String, bool)> programInfoRows(ProgramDetail d) {
  final r = d.row;
  final endDate = r.endedAt ?? d.endedAt;
  final rows = <(String, String, bool)>[
    ('Nhà cung cấp', r.supplierName, false),
    ('Loại', programKindShort(r.kind), false),
    ('Bắt đầu', formatDateDdMmYyyy(r.startedOn), true),
    if (r.status == ProgramStatus.ended && endDate != null)
      ('Kết thúc', formatDateDdMmYyyy(endDate), true),
    ('Ưu đãi', programSummary(r), false),
    if (d.note != null && d.note!.trim().isNotEmpty)
      ('Ghi chú', d.note!.trim(), false),
  ];
  return rows;
}

String? programFormReason(ProgramFormState s) => s.reason;

bool programFormCanSave(ProgramFormState s) => s.canSave;

String programKindExampleWeb(ProgramKind k) => switch (k) {
      ProgramKind.tierDiscount => 'Mua từ 100 hộp giảm 3%',
      ProgramKind.buyXGetY => 'Mua 10 tặng 1',
      ProgramKind.volumeRebate => 'Đủ 500 hộp được 2,5%',
    };

String programKindExampleMobile(ProgramKind k) => switch (k) {
      ProgramKind.tierDiscount => 'VD: từ 100 hộp giảm 3%',
      ProgramKind.buyXGetY => 'VD: mua 10 tặng 1',
      ProgramKind.volumeRebate => 'VD: đạt 300 hộp giảm 3% tổng tiền mua',
    };

VIcons programKindIconWeb(ProgramKind k) => switch (k) {
      ProgramKind.tierDiscount => VIcons.badgePercent,
      ProgramKind.buyXGetY => VIcons.inventory,
      ProgramKind.volumeRebate => VIcons.coins,
    };

VIcons programKindIconMobile(ProgramKind k) => switch (k) {
      ProgramKind.tierDiscount => VIcons.tag,
      ProgramKind.buyXGetY => VIcons.inventory,
      ProgramKind.volumeRebate => VIcons.trendingUp,
    };

String vnd(int value) => moneyWithSpace(value);

String formatDateTimeDdMmYyyyHm(DateTime dt) {
  final d = formatDateDdMmYyyy(dt);
  final h = dt.hour.toString().padLeft(2, '0');
  final m = dt.minute.toString().padLeft(2, '0');
  return '$d $h:$m';
}
