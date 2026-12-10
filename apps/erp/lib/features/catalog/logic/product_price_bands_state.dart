import 'package:equatable/equatable.dart';
import 'package:erp/features/catalog/data/models.dart';

abstract class ProductPriceBandsState extends Equatable {
  const ProductPriceBandsState();

  @override
  List<Object?> get props => [];
}

class ProductPriceBandsInitial extends ProductPriceBandsState {}

class ProductPriceBandsLoading extends ProductPriceBandsState {}

class ProductPriceBandsMissingBaseUnit extends ProductPriceBandsState {}

class ProductPriceBandsLoaded extends ProductPriceBandsState {
  final ProductUnitPriceBandsDto data;

  const ProductPriceBandsLoaded(this.data);

  @override
  List<Object?> get props => [data];
}

class ProductPriceBandsFailure extends ProductPriceBandsState {
  final String error;
  final bool canRetry;

  const ProductPriceBandsFailure(this.error, {this.canRetry = true});

  @override
  List<Object?> get props => [error, canRetry];
}
