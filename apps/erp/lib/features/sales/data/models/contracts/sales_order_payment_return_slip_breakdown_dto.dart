import 'money_dto.dart';

final class SalesOrderPaymentReturnSlipBreakdownDto {
  const SalesOrderPaymentReturnSlipBreakdownDto({
    required this.slipNumber,
    required this.customerPaysExtra,
    this.netDifference,
    this.paidCashExtra,
    this.paidBankExtra,
  });

  final String slipNumber;
  final MoneyDto customerPaysExtra;
  final MoneyDto? netDifference;
  final MoneyDto? paidCashExtra;
  final MoneyDto? paidBankExtra;
}
