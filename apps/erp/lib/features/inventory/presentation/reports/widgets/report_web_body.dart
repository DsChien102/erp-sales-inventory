import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Thân thẻ báo cáo web: [head] (dải số liệu, dòng tên cột) và [foot] đứng yên,
/// chỉ [rows] cuộn — như Tồn kho, Kiểm kê. Đổi [scrollKey] thì về lại đầu.
///
/// Cửa sổ thấp tới mức phần đứng yên chiếm gần hết thẻ thì cả thân cùng cuộn.
class ReportWebBody extends StatelessWidget {
  const ReportWebBody({
    super.key,
    required this.head,
    required this.rows,
    required this.foot,
    this.scrollKey,
  });

  final List<Widget> head;
  final Widget rows;
  final Widget foot;
  final Key? scrollKey;

  /// Phần đứng yên cao nhất (Lãi gộp) cộng chừng hai dòng.
  static const _minFixedHeight = 360.0;

  @override
  Widget build(BuildContext context) {
    final footer = DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.vColors.borderDefault)),
      ),
      child: foot,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxHeight < _minFixedHeight) {
          return SingleChildScrollView(
            key: scrollKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [...head, rows, footer],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...head,
            Expanded(child: SingleChildScrollView(key: scrollKey, child: rows)),
            footer,
          ],
        );
      },
    );
  }
}
