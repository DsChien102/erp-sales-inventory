/// "20" / "2.5" (bỏ ".0"). (trước đây ở ProductConversionUnitItem).
String formatConversionRate(double r) =>
    r == r.roundToDouble() ? r.toInt().toString() : r.toString();
