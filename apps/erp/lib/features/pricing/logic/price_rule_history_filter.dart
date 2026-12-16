import 'package:equatable/equatable.dart';

enum PriceRuleHistoryQuick { all, priceEdit, toggle }

enum PriceRuleHistoryType {
  all('Tất cả'),
  created('Tạo giá riêng'),
  updated('Sửa giá'),
  disabled('Tắt'),
  reenabled('Bật lại');

  const PriceRuleHistoryType(this.label);
  final String label;
}

enum PriceRuleHistoryTime {
  all('Tất cả', null),
  days7('7 ngày gần đây', 7),
  days30('30 ngày gần đây', 30),
  days90('90 ngày gần đây', 90);

  const PriceRuleHistoryTime(this.label, this.days);
  final String label;
  final int? days;
}

final class PriceRuleHistoryFilter extends Equatable {
  const PriceRuleHistoryFilter({
    this.quick = PriceRuleHistoryQuick.all,
    this.type = PriceRuleHistoryType.all,
    this.time = PriceRuleHistoryTime.all,
    this.query = '',
    this.newestFirst = true,
  });

  final PriceRuleHistoryQuick quick;
  final PriceRuleHistoryType type;
  final PriceRuleHistoryTime time;
  final String query;
  final bool newestFirst;

  bool get isFiltered =>
      type != PriceRuleHistoryType.all || time != PriceRuleHistoryTime.all;

  int get activeCount =>
      (type != PriceRuleHistoryType.all ? 1 : 0) +
      (time != PriceRuleHistoryTime.all ? 1 : 0);

  PriceRuleHistoryFilter copyWith({
    PriceRuleHistoryQuick? quick,
    PriceRuleHistoryType? type,
    PriceRuleHistoryTime? time,
    String? query,
    bool? newestFirst,
  }) {
    return PriceRuleHistoryFilter(
      quick: quick ?? this.quick,
      type: type ?? this.type,
      time: time ?? this.time,
      query: query ?? this.query,
      newestFirst: newestFirst ?? this.newestFirst,
    );
  }

  @override
  List<Object?> get props => [quick, type, time, query, newestFirst];
}
