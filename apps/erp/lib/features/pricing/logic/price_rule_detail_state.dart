import 'package:equatable/equatable.dart';
import '../data/models.dart';

/// Trạng thái cubit chi tiết giá riêng (S3).
sealed class PriceRuleDetailState extends Equatable {
  const PriceRuleDetailState();

  @override
  List<Object?> get props => [];
}

final class PriceRuleDetailInitial extends PriceRuleDetailState {
  const PriceRuleDetailInitial();
}

final class PriceRuleDetailLoading extends PriceRuleDetailState {
  const PriceRuleDetailLoading();
}

final class PriceRuleDetailLoaded extends PriceRuleDetailState {
  const PriceRuleDetailLoaded({
    required this.rule,
    this.recentActivities = const [],
    this.recentFailed = false,
  });

  final CustomerPriceRuleDetailDto rule;
  final List<CustomerPriceRuleActivityDto> recentActivities;
  final bool recentFailed;

  @override
  List<Object?> get props => [rule, recentActivities, recentFailed];
}

final class PriceRuleDetailNotFound extends PriceRuleDetailState {
  const PriceRuleDetailNotFound();
}

final class PriceRuleDetailNoPermission extends PriceRuleDetailState {
  const PriceRuleDetailNoPermission();
}

final class PriceRuleDetailError extends PriceRuleDetailState {
  const PriceRuleDetailError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
