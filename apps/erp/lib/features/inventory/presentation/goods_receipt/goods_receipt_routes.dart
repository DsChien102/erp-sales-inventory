import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_repository.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_cubit.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_list_cubit.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_detail_page.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_header_page.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_line_editor_page.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_lines_page.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_list_page.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_result_page.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_review_page.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_tab_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

List<RouteBase> goodsReceiptRoutes({
  GoodsReceiptRepository? repository,
  SupplierProgramRepository? programs,
}) {
  GoodsReceiptRepository resolveRepo(BuildContext context) {
    if (repository != null) return repository;
    try {
      return context.read<GoodsReceiptRepository>();
    } catch (_) {
      return getIt<GoodsReceiptRepository>();
    }
  }

  SupplierProgramRepository resolvePrograms(BuildContext context) {
    if (programs != null) return programs;
    try {
      return context.read<SupplierProgramRepository>();
    } catch (_) {
      return getIt<SupplierProgramRepository>();
    }
  }

  return [
    GoRoute(
      path: '/warehouse/receipts',
      name: 'warehouse.receipts',
      pageBuilder: (context, state) {
        final supplierId = state.uri.queryParameters['supplier_id'];
        return WarehouseTabPage<void>(
          key: state.pageKey,
          name: state.name,
          child: BlocProvider(
            create: (_) => ReceiptListCubit(
              repository: resolveRepo(context),
              initialSupplierId: supplierId,
            )..load(),
            child: const ReceiptListPage(),
          ),
        );
      },
      routes: [
        ShellRoute(
          builder: (context, state, child) {
            return BlocProvider(
              create: (_) => ReceiptDraftCubit(
                repository: resolveRepo(context),
                programs: resolvePrograms(context),
              )..load(),
              child: child,
            );
          },
          routes: [
            GoRoute(
              path: 'new',
              builder: (context, state) => ReceiptHeaderPage(
                onContinue: () => context.push('/warehouse/receipts/new/lines'),
              ),
              routes: [
                GoRoute(
                  path: 'lines',
                  builder: (context, state) => ReceiptLinesPage(
                    onContinue: () async {
                      await context.read<ReceiptDraftCubit>().prepareReview();
                      if (context.mounted) {
                        context.push('/warehouse/receipts/new/review');
                      }
                    },
                    onEditLine: (key) => context.push(
                      '/warehouse/receipts/new/lines/editor?key=$key',
                    ),
                  ),
                  routes: [
                    GoRoute(
                      path: 'editor',
                      builder: (context, state) {
                        final lineKey = state.uri.queryParameters['key'] ?? '';
                        return ReceiptLineEditorPage(
                          lineKey: lineKey,
                          onDone: () => context.pop(),
                        );
                      },
                    ),
                  ],
                ),
                GoRoute(
                  path: 'review',
                  builder: (context, state) => ReceiptReviewPage(
                    onSuccess: (result) {
                      context.go(
                        '/warehouse/receipts/${result.receiptId}/result',
                        extra: result,
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: ':id/result',
          name: 'warehouse.receipts.result',
          redirect: (context, state) {
            if (state.extra is! RecordReceiptResult) {
              final id = Uri.encodeComponent(state.pathParameters['id']!);
              return '/warehouse/receipts/$id';
            }
            return null;
          },
          pageBuilder: (context, state) {
            final extraResult = state.extra! as RecordReceiptResult;
            return InventorySubroutePage<void>(
              key: state.pageKey,
              name: state.name,
              maxWidth: 960,
              background: context.vColors.background,
              topInset: 88, // 32 scrim padding + 56 margin-top (t7.css:1305)
              child: ReceiptResultPage(result: extraResult),
            );
          },
        ),
        GoRoute(
          path: ':id',
          name: 'warehouse.receipts.detail',
          pageBuilder: (context, state) {
            final id = state.pathParameters['id']!;
            final initialNo = state.extra is String ? state.extra as String : null;
            return InventorySubroutePage<void>(
              key: state.pageKey,
              name: state.name,
              maxWidth: 960,
              background: context.vColors.background, // t7.css:672
              child: ReceiptDetailPage(
                receiptId: id,
                initialNo: initialNo,
              ),
            );
          },
        ),
      ],
    ),
  ];
}
