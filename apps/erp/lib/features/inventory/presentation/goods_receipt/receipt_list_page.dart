import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_list_narrow.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_list_wide.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_tabs.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_frame.dart';
import 'package:flutter/material.dart';

class ReceiptListPage extends StatefulWidget {
  const ReceiptListPage({super.key});

  @override
  State<ReceiptListPage> createState() => _ReceiptListPageState();
}

class _ReceiptListPageState extends State<ReceiptListPage> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = warehouseUsesWebLayout(MediaQuery.sizeOf(context));
    if (wide) {
      return WarehouseWebFrame(
        active: WarehouseTab.receipts,
        fillChild: true,
        child: ReceiptListWide(
          searchController: _searchController,
          searchFocusNode: _searchFocusNode,
        ),
      );
    }
    return ReceiptListNarrow(
      searchController: _searchController,
      searchFocusNode: _searchFocusNode,
    );
  }
}
