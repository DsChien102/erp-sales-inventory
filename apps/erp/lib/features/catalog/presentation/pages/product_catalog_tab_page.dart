import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/wide_layout.dart';
import '../../data/models.dart';
import '../../data/product_repository.dart';
import '../../logic/product_list_cubit.dart';
import '../../logic/product_list_filter.dart';
import '../../logic/product_list_state.dart';
import '../models/product_list_item_model.dart';
import '../models/product_readiness_status.dart';
import '../widgets/list/product_list_narrow.dart';
import '../widgets/list/product_list_wide.dart';
import '../widgets/list/product_stock_filter_sheet.dart';
import 'product_control_center_page.dart';

/// SP-01. Giữ điều hướng và cuộn; bố cục do widget iPhone / web vẽ.
class ProductCatalogTabPage extends StatefulWidget {
  const ProductCatalogTabPage({
    super.key,
    this.cubit,
    this.selectedId,
    this.compact = false,
  });

  /// Cubit do [ProductAreaShell] cấp. Có thì trang dùng nó và không đóng;
  /// không có thì trang tự tạo và tự đóng.
  final ProductListCubit? cubit;

  /// Sản phẩm đang mở ở ngăn bên phải (web); dòng tương ứng được đánh dấu chọn.
  final String? selectedId;

  /// Web đang mở ngăn: bảng thu còn 3 cột.
  final bool compact;

  @override
  State<ProductCatalogTabPage> createState() => _ProductCatalogTabPageState();
}

class _ProductCatalogTabPageState extends State<ProductCatalogTabPage> {
  final ScrollController _scrollController = ScrollController();
  late final ProductListCubit _cubit;
  late final bool _ownsCubit;

  /// Nạp thêm vừa lỗi: chờ thao tác cuộn mới, không để đà cuộn còn lại gọi lại liên tục.
  bool _waitForNewScroll = false;

  @override
  void initState() {
    super.initState();
    _ownsCubit = widget.cubit == null;
    _cubit =
        widget.cubit ??
        (ProductListCubit(productRepository: GetIt.instance<ProductRepository>())
          ..fetchProducts(criteria: productListCriteria(ProductListFilter.all)));
    _scrollController.addListener(_onScroll);
    _fillViewport();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    if (_ownsCubit) {
      _cubit.close();
    }
    super.dispose();
  }

  void _onScroll() {
    if (_waitForNewScroll || !_scrollController.hasClients) return;

    final state = _cubit.state;
    if (state is ProductListLoading) return;
    if (state is ProductListLoaded && state.hasReachedMax) return;

    final position = _scrollController.position;
    final nearBottom = position.pixels >= position.maxScrollExtent - 200;
    final contentShorterThanViewport = position.maxScrollExtent <= 0;
    if (!nearBottom && !contentShorterThanViewport) return;

    _cubit.fetchProducts();
  }

  Future<void> _refresh() => _cubit.fetchProducts(isRefresh: true);

  Future<void> _onStockFilter() async {
    final choice = await showProductStockFilterSheet(
      context,
      current: _cubit.filter,
      inStockCount: _cubit.inStockCount,
      outOfStockCount: _cubit.outOfStockCount,
    );
    if (choice == null || !mounted) return;
    final stockOn =
        _cubit.filter == ProductListFilter.inStock || _cubit.filter == ProductListFilter.outOfStock;
    // "Tất cả" chỉ bỏ lọc tồn, không đụng chip trạng thái.
    if (choice == ProductListFilter.all && !stockOn) return;
    await _cubit.selectFilter(choice);
  }

  Future<void> _open(ProductListItemModel model) async {
    final location = '/products/items/${model.id}';
    final extra = ProductControlCenterRouteArgs(product: model);
    if (isWideLayout(context)) {
      if (widget.selectedId == model.id) return;
      context.go(location, extra: extra);
      return;
    }
    await context.push(location, extra: extra);
    if (mounted) _refresh();
  }

  void _openItem(ProductListItemDto dto) {
    _open(
      ProductListItemModel(
        id: dto.id,
        name: dto.name,
        tradeName: dto.tradeName,
        sku: dto.sku,
        barcode: dto.barcode,
        imageUrl: dto.primaryImageUrl,
        businessStatus: dto.businessStatus,
        readinessStatus: dto.readinessSummary.status == ReadinessStatus.readyToSell
            ? ProductReadinessStatus.ready
            : ProductReadinessStatus.needsReview,
        listBeforeVat: dto.listBeforeVat,
        floorBeforeVat: dto.floorBeforeVat,
        listAfterVat: dto.listAfterVat,
        floorAfterVat: dto.floorAfterVat,
        baseUnit: dto.baseUnit,
        stockQty: dto.stockQuantity,
        stockLabel: dto.stockLabel,
      ),
    );
  }

  Future<void> _onCreateProduct() async {
    final created = await context.push<ProductListItemModel>('/products/items/new');
    if (!mounted) return;
    _refresh();
    if (created != null) await _open(created);
  }

  /// Web: trang đầu có thể ngắn hơn khung bảng (không cuộn được) → nạp tiếp luôn.
  void _fillViewport() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = _cubit.state;
      if (state is! ProductListLoaded || state.loadMoreError != null) return;
      if (!mounted || !_scrollController.hasClients) return;
      // Bảng đang bị gỡ (đổi bề ngang) có thể chưa dựng kích thước.
      final position = _scrollController.position;
      if (!position.hasContentDimensions) return;
      if (position.maxScrollExtent <= 0) _onScroll();
    });
  }

  void _onLoadMoreFailed(BuildContext context, ProductListState state) {
    VToast.show(
      context,
      title: 'Không tải thêm được',
      // VToast chỉ hiện `message`; title dùng cho trình đọc màn hình.
      message: 'Không tải thêm được. ${(state as ProductListLoaded).loadMoreError}',
      type: VToastType.danger,
    );
    _waitForNewScroll = true;
    _cubit.clearLoadMoreError();
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWideLayout(context);

    return BlocProvider.value(
      value: _cubit,
      child: MultiBlocListener(
        listeners: [
          BlocListener<ProductListCubit, ProductListState>(
            listenWhen: (_, current) =>
                current is ProductListLoaded && current.loadMoreError != null,
            listener: _onLoadMoreFailed,
          ),
          BlocListener<ProductListCubit, ProductListState>(
            listenWhen: (previous, current) =>
                previous is ProductListLoading &&
                current is ProductListLoaded &&
                !current.hasReachedMax &&
                current.loadMoreError == null,
            listener: (_, _) => _fillViewport(),
          ),
        ],
        child: Scaffold(
          key: const Key('wgt_e01_u01_fr01_01'),
          backgroundColor: context.vColors.background,
          body: NotificationListener<UserScrollNotification>(
            onNotification: (notification) {
              if (notification.direction != ScrollDirection.idle) {
                _waitForNewScroll = false;
              }
              return false;
            },
            child: wide
                ? ProductListWide(
                    scrollController: _scrollController,
                    selectedId: widget.selectedId,
                    compact: widget.compact,
                    onSearch: _cubit.searchByKeyword,
                    onOpen: _openItem,
                    onCreate: _onCreateProduct,
                  )
                : ProductListNarrow(
                    scrollController: _scrollController,
                    selectedId: widget.selectedId,
                    onSearch: _cubit.searchByKeyword,
                    onRefresh: _refresh,
                    onOpen: _openItem,
                    onCreate: _onCreateProduct,
                    onStockFilter: _onStockFilter,
                  ),
          ),
        ),
      ),
    );
  }
}
