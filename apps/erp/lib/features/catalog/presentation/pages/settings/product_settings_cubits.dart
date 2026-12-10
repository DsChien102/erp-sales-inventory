import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/injection.dart';
import '../../../data/custom_field_repository.dart';
import '../../../data/product_price_repository.dart';
import '../../../logic/custom_field_config_cubit.dart';
import '../../../logic/store_price_rule_settings_cubit.dart';

/// Giữ một cặp cubit dùng chung cho cả khu Cài đặt sản phẩm + các hộp thoại
/// nằm trên `rootNavigatorKey` (Q3). Đếm tham chiếu về 0 khi rời khu thì đóng.
class ProductSettingsCubits {
  CustomFieldConfigCubit? _customFieldConfigCubit;
  StorePriceRuleSettingsCubit? _storePriceRuleSettingsCubit;
  int _refCount = 0;

  @visibleForTesting
  bool get isActive => _refCount > 0;

  ({
    CustomFieldConfigCubit customFieldConfig,
    StorePriceRuleSettingsCubit storePriceRule,
  })
  acquire() {
    if (_customFieldConfigCubit == null || _customFieldConfigCubit!.isClosed) {
      _customFieldConfigCubit = CustomFieldConfigCubit(
        customFieldRepository: getIt<CustomFieldRepository>(),
      )..loadGroups();
    }
    if (_storePriceRuleSettingsCubit == null || _storePriceRuleSettingsCubit!.isClosed) {
      _storePriceRuleSettingsCubit = StorePriceRuleSettingsCubit(
        productPriceRepository: getIt<ProductPriceRepository>(),
      )..loadRule();
    }
    _refCount++;
    return (
      customFieldConfig: _customFieldConfigCubit!,
      storePriceRule: _storePriceRuleSettingsCubit!,
    );
  }

  void release() {
    if (_refCount > 0) {
      _refCount--;
    }
    if (_refCount == 0) {
      _customFieldConfigCubit?.close();
      _storePriceRuleSettingsCubit?.close();
      _customFieldConfigCubit = null;
      _storePriceRuleSettingsCubit = null;
    }
  }

  @visibleForTesting
  void reset() {
    _refCount = 0;
    _customFieldConfigCubit?.close();
    _storePriceRuleSettingsCubit?.close();
    _customFieldConfigCubit = null;
    _storePriceRuleSettingsCubit = null;
  }
}

final productSettingsCubits = ProductSettingsCubits();

/// Bọc cả `ProductSettingsAreaShell` lẫn `child` của mọi `ProductSubroutePage`
/// trong khu Cài đặt sản phẩm để hộp thoại trên `rootNavigatorKey` đọc được
/// cùng cubit của khu (Q3).
class ProductSettingsCubitsScope extends StatefulWidget {
  const ProductSettingsCubitsScope({
    super.key,
    required this.child,
    this.cubits,
  });

  final Widget child;
  final ProductSettingsCubits? cubits;

  @override
  State<ProductSettingsCubitsScope> createState() => _ProductSettingsCubitsScopeState();
}

class _ProductSettingsCubitsScopeState extends State<ProductSettingsCubitsScope> {
  late final ProductSettingsCubits _manager;
  late final CustomFieldConfigCubit _customFieldConfigCubit;
  late final StorePriceRuleSettingsCubit _storePriceRuleSettingsCubit;

  @override
  void initState() {
    super.initState();
    _manager = widget.cubits ?? productSettingsCubits;
    final acquired = _manager.acquire();
    _customFieldConfigCubit = acquired.customFieldConfig;
    _storePriceRuleSettingsCubit = acquired.storePriceRule;
  }

  @override
  void dispose() {
    _manager.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<CustomFieldConfigCubit>.value(
          value: _customFieldConfigCubit,
        ),
        BlocProvider<StorePriceRuleSettingsCubit>.value(
          value: _storePriceRuleSettingsCubit,
        ),
      ],
      child: widget.child,
    );
  }
}
