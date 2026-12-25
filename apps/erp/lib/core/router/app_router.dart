import 'package:flutter/material.dart';
import '../config/wide_layout.dart';
import 'package:erp/features/assistant/data.dart';
import 'package:erp/features/assistant/logic.dart';
import 'package:erp/features/assistant/presentation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:go_router/go_router.dart';
import 'package:erp/core/iam/iam_codes.dart';
import 'package:erp/features/catalog/presentation.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/presentation/widgets/contacts/partner_contact_form_args.dart';
import 'package:erp/features/partner/presentation/widgets/contacts/partner_contact_select_args.dart';
import 'package:erp/features/pricing/data/models.dart';
import '../../features/einvoice/data/einvoice_configuration_repository.dart';
import '../../features/einvoice/presentation/routing/einvoice_settings_routes.dart';
import 'package:erp/features/auth/data/auth_repository.dart';
import 'package:erp/features/auth/data/invitation_acceptance_repository.dart';
import 'package:erp/features/iam/data/account_repository.dart';
import 'package:erp/features/iam/data/audit_log_repository.dart';
import 'package:erp/features/iam/data/invitation_repository.dart';
import 'package:erp/features/iam/data/member_repository.dart';
import 'package:erp/features/iam/data/organization_repository.dart';
import 'package:erp/features/iam/presentation.dart';
import 'package:erp/features/iam/data/payment_account_repository.dart';
import 'package:erp/features/iam/presentation/payment_account/payment_account_page.dart';

// Sales (typed routes via go_router_builder)
import '../../features/sales/presentation/navigation/sales_typed_routes.dart';
import '../../features/sales/presentation/routing/sales_order_detail_route.dart';

// More Pages
import '../../features/more/presentation/pages/system_settings_page.dart';
import '../../features/more/presentation/pages/users_and_roles_page.dart';

// Inventory
import '../../features/inventory/data/goods_receipt/goods_receipt_repository.dart';
import '../../features/inventory/presentation/goods_receipt/goods_receipt_routes.dart';
import '../../features/inventory/presentation/goods_receipt/receipt_history_section.dart';
import '../../features/inventory/presentation/hub/warehouse_hub_routes.dart';
import '../../features/inventory/presentation/stock/stock_routes.dart';
import '../../features/inventory/presentation/stock_policy/stock_policy_routes.dart';
import '../../features/inventory/presentation/costing/costing_routes.dart';
import '../../features/inventory/presentation/reports/reports_routes.dart';
import '../../features/inventory/presentation/stocktake/stocktake_routes.dart';
import '../../features/inventory/presentation/supplier_program/supplier_program_routes.dart';
import '../../features/inventory/presentation/supplier_program/supplier_programs_section.dart';

// Auth
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/invitation_token_page.dart';
import '../../features/auth/presentation/pages/no_organization_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/auth/presentation/pages/verify_email_page.dart';

// Dashboard & Shell
import '../../features/dashboard/data/home_repository.dart';
import '../../features/dashboard/presentation/erp_tab_scaffold.dart';
import '../../features/dashboard/presentation/home_tab_page.dart';
import '../../features/dashboard/presentation/store_shell.dart';
import '../../features/more/presentation/pages/more_page.dart';
import '../../features/sales/presentation/pages/sales_order_list_page.dart';
import '../../features/catalog/presentation/pages/product_catalog_tab_page.dart';
import '../../features/partner/presentation/pages/partner_list_page.dart';
import '../../features/partner/presentation/partner_area_shell.dart';
import '../../features/receivable/presentation/receivable_routes.dart';
import '../../features/receivable/presentation/widgets/customer_receivable_summary_card.dart';
import '../../features/partner/presentation/widgets/partner_no_permission_view.dart';
import '../../features/partner/logic/partner_list_cubit.dart';
import '../../features/partner/logic/partner_permissions.dart';

// Catalog
import '../../features/catalog/presentation/pages/product_guided_create_page.dart';
import '../../features/catalog/presentation/pages/product_control_center_page.dart';
import '../../features/catalog/presentation/routing/product_subroute_page.dart';
import '../../features/catalog/presentation/routing/product_leave_guard.dart';
import '../../features/catalog/presentation/routing/product_pcc_base.dart';
import '../../features/catalog/presentation/pages/product_manual_base_price_page.dart';
import '../../features/catalog/presentation/pages/product_price_bands_page.dart';
import '../../features/catalog/presentation/pages/edit_product_unit_price_band_page.dart';
import '../../features/catalog/presentation/pages/product_readiness_checklist_page.dart';
import '../../features/catalog/presentation/pages/product_measurement_units_page.dart';
import '../../features/catalog/presentation/pages/product_note_edit_page.dart';
import '../../features/catalog/presentation/pages/product_profile_maintenance_page.dart';
import '../../features/catalog/presentation/pages/product_images_maintenance_page.dart';
import '../../features/catalog/presentation/pages/product_change_history_page.dart';
import '../../features/catalog/presentation/pages/product_custom_field_group_edit_page.dart';
import '../../features/catalog/presentation/pages/settings/product_settings_page.dart';
import '../../features/catalog/presentation/pages/settings/product_settings_area_shell.dart';
import '../../features/catalog/presentation/pages/settings/product_settings_cubits.dart';
import '../../features/catalog/presentation/pages/settings/custom_field_groups_page.dart';
import '../../features/catalog/presentation/pages/settings/upsert_custom_field_group_page.dart';
import '../../features/catalog/presentation/pages/settings/custom_field_group_detail_page.dart';
import '../../features/catalog/presentation/pages/settings/upsert_custom_field_page.dart';
import '../../features/catalog/presentation/pages/settings/store_price_rule_settings_page.dart';
import '../../features/catalog/presentation/pages/settings/edit_store_price_rule_page.dart';
import '../../features/catalog/presentation/pages/settings/store_price_rule_change_history_page.dart';

// Partner
import '../../features/partner/presentation/pages/partner_create_page.dart';
import '../../features/partner/presentation/pages/partner_detail_page.dart';
import '../../features/partner/presentation/pages/partner_contacts_page.dart';
import '../../features/partner/presentation/pages/partner_contact_form_page.dart';
import '../../features/partner/presentation/pages/partner_contact_select_page.dart';
import '../../features/partner/presentation/pages/partner_transform_page.dart';
import '../../features/partner/data/partner_repository.dart';
import '../../features/partner/presentation/pages/partner_change_history_page.dart';

// Pricing
import '../../features/pricing/presentation/pages/pricing_list_page.dart';
import '../../features/pricing/presentation/pages/pricing_detail_page.dart';
import '../../features/pricing/presentation/pages/pricing_form_page.dart';
import '../../features/pricing/presentation/pages/pricing_history_page.dart';
import '../../features/pricing/presentation/routing/pricing_leave_guard.dart';
import '../../features/pricing/presentation/routing/pricing_subroute_page.dart';

import '../di/injection.dart';
import '../errors/app_exception.dart';
import '../session/session_controller.dart';
import '../session/session_state.dart';
import 'root_navigator_key.dart';
import 'route_guard.dart';
import 'session_refresh.dart';

/// Checklist và lịch sử: route con của PCC trên navigator gốc (web hộp thoại, iPhone toàn màn).
/// [view] = nhánh `/products/items/:productId/view` (trợ lý AI, tạo trùng mã).
List<RouteBase> _productSubroutes({bool view = false}) {
  final suffix = view ? '.view' : '';
  String fallback(GoRouterState state) =>
      '/products/items/${state.pathParameters['productId']}${view ? '/view' : ''}';
  return [
    GoRoute(
      path: 'checklist',
      name: 'products.items.pcc.checklist$suffix',
      parentNavigatorKey: rootNavigatorKey,
      redirect: (context, state) =>
          state.extra is ProductReadinessChecklistRouteArgs ? null : fallback(state),
      pageBuilder: (context, state) {
        final args = state.extra as ProductReadinessChecklistRouteArgs;
        return ProductSubroutePage(
          key: state.pageKey,
          maxWidth: 560,
          child: ProductReadinessChecklistPage(
            readinessView: args.readinessView,
            product: args.product,
            customFieldGroupCards: args.customFieldGroupCards,
          ),
        );
      },
    ),
    GoRoute(
      path: 'change-history',
      name: 'products.items.pcc.change-history$suffix',
      parentNavigatorKey: rootNavigatorKey,
      redirect: (context, state) =>
          state.extra is ProductListItemModel ? null : fallback(state),
      pageBuilder: (context, state) {
        final product = state.extra as ProductListItemModel;
        return ProductSubroutePage(
          key: state.pageKey,
          maxWidth: 880,
          child: ProductChangeHistoryPage(productId: product.id, productName: product.name),
        );
      },
    ),
    GoRoute(
      path: 'profile-maintenance',
      name: 'products.items.pcc.profile-maintenance$suffix',
      parentNavigatorKey: rootNavigatorKey,
      redirect: (context, state) =>
          state.extra is ProductListItemModel ? null : fallback(state),
      pageBuilder: (context, state) => ProductSubroutePage(
        key: state.pageKey,
        maxWidth: 560,
        child: ProductProfileMaintenancePage(product: state.extra as ProductListItemModel),
      ),
    ),
    GoRoute(
      path: 'images-maintenance',
      name: 'products.items.pcc.images-maintenance$suffix',
      parentNavigatorKey: rootNavigatorKey,
      redirect: (context, state) =>
          state.extra is ProductListItemModel ? null : fallback(state),
      pageBuilder: (context, state) => ProductSubroutePage(
        key: state.pageKey,
        maxWidth: 560,
        child: ProductImagesMaintenancePage(product: state.extra as ProductListItemModel),
      ),
    ),
    GoRoute(
      path: 'note',
      name: 'products.items.pcc.note$suffix',
      parentNavigatorKey: rootNavigatorKey,
      redirect: (context, state) =>
          state.extra is ProductNoteEditRouteArgs ? null : fallback(state),
      pageBuilder: (context, state) => ProductSubroutePage(
        key: state.pageKey,
        maxWidth: 560,
        child: ProductNoteEditPage(args: state.extra as ProductNoteEditRouteArgs),
      ),
    ),
    GoRoute(
      path: 'measurement-units',
      name: 'products.items.pcc.measurement-units$suffix',
      parentNavigatorKey: rootNavigatorKey,
      redirect: (context, state) => state.extra is ProductMeasurementUnitsRouteArgs
          ? null
          : productPccBase(state.matchedLocation),
      pageBuilder: (context, state) => ProductSubroutePage(
        key: state.pageKey,
        maxWidth: 600,
        child: ProductMeasurementUnitsPage(
          product: (state.extra as ProductMeasurementUnitsRouteArgs).product,
        ),
      ),
    ),
    GoRoute(
      path: 'manual-base-price',
      name: 'products.items.pcc.manual-base-price$suffix',
      parentNavigatorKey: rootNavigatorKey,
      redirect: (context, state) => state.extra is ProductManualBasePriceRouteArgs
          ? null
          : productPccBase(state.matchedLocation),
      pageBuilder: (context, state) {
        final args = state.extra as ProductManualBasePriceRouteArgs;
        return ProductSubroutePage(
          key: state.pageKey,
          maxWidth: 600,
          child: ProductManualBasePricePage(
            product: args.product,
            basePriceCard: args.basePriceCard,
          ),
        );
      },
    ),
    GoRoute(
      path: 'price-bands',
      name: 'products.items.pcc.price-bands$suffix',
      parentNavigatorKey: rootNavigatorKey,
      // Không redirect theo `extra`: go_router chạy redirect của mọi route trong chuỗi khớp với
      // cùng `extra` (SP-13 đẩy `EditProductUnitPriceBandRouteArgs`), và Back / Forward của trình
      // duyệt trả `extra == null`. Tên sản phẩm lấy từ args nào có.
      pageBuilder: (context, state) {
        final extra = state.extra;
        final name = switch (extra) {
          ProductPriceBandsRouteArgs a => a.productName,
          EditProductUnitPriceBandRouteArgs a => a.productName,
          _ => '',
        };
        return ProductSubroutePage(
          key: state.pageKey,
          maxWidth: 760,
          hideWhenCovered: true,
          child: ProductPriceBandsPage(
            args: ProductPriceBandsRouteArgs(
              productId: state.pathParameters['productId']!,
              productName: name,
            ),
          ),
        );
      },
      routes: [
        GoRoute(
          path: 'edit',
          name: 'products.items.pcc.price-bands.edit$suffix',
          parentNavigatorKey: rootNavigatorKey,
          redirect: (context, state) => state.extra is EditProductUnitPriceBandRouteArgs
              ? null
              : '${productPccBase(state.matchedLocation)}/price-bands',
          pageBuilder: (context, state) => ProductSubroutePage(
            key: state.pageKey,
            maxWidth: 680,
            child: EditProductUnitPriceBandPage(
              args: state.extra as EditProductUnitPriceBandRouteArgs,
            ),
          ),
        ),
      ],
    ),
    GoRoute(
      path: 'custom-fields/edit',
      name: 'products.items.pcc.custom-fields.edit$suffix',
      parentNavigatorKey: rootNavigatorKey,
      onExit: ProductLeaveGuard.onExit,
      redirect: (context, state) =>
          state.extra is ProductCustomFieldGroupEditRouteArgs ? null : fallback(state),
      pageBuilder: (context, state) => ProductSubroutePage(
        key: state.pageKey,
        maxWidth: 560,
        child: ProductCustomFieldGroupEditPage(
          args: state.extra as ProductCustomFieldGroupEditRouteArgs,
        ),
      ),
    ),
  ];
}

final appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/',
  refreshListenable: sessionRefresh,
  redirect: (context, state) {
    if (!getIt.isRegistered<SessionController>()) return null;
    return routeGuard(
      session: getIt<SessionController>().state,
      location: state.matchedLocation,
    );
  },
  routes: [
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return LoginPage(
          auth: getIt<AuthRepository>(),
          session: getIt<SessionController>(),
          prefilledEmail: extra?['prefilledEmail'] as String?,
          organizationName: extra?['organizationName'] as String?,
          showSuccessBanner: extra?['showSuccessBanner'] as bool? ?? false,
          passwordResetSuccess: extra?['passwordResetSuccess'] as bool? ?? false,
        );
      },
      routes: [
        GoRoute(
          path: 'reset-password',
          name: 'login.reset_password',
          builder: (context, state) {
            final email = state.extra as String? ?? '';
            return ResetPasswordPage(
              authRepository: getIt<AuthRepository>(),
              requestEmail: email,
            );
          },
        ),
      ],
    ),
    GoRoute(
      path: '/signup',
      name: 'signup',
      builder: (context, state) => SignupPage(
        auth: getIt<AuthRepository>(),
        session: getIt<SessionController>(),
      ),
    ),
    GoRoute(
      path: '/verify-email',
      name: 'verify_email',
      builder: (context, state) {
        final extra = state.extra;
        final email = extra is String ? extra : state.uri.queryParameters['email'] ?? '';
        return VerifyEmailPage(
          email: email,
          auth: getIt<AuthRepository>(),
          session: getIt<SessionController>(),
        );
      },
    ),
    GoRoute(
      path: '/no-organization',
      name: 'no_organization',
      builder: (context, state) => NoOrganizationPage(
        session: getIt<SessionController>(),
      ),
    ),
    GoRoute(
      path: '/invitation',
      name: 'invitation',
      builder: (context, state) => InvitationTokenPage(
        invitations: getIt<InvitationAcceptanceRepository>(),
        auth: getIt<AuthRepository>(),
        session: getIt<SessionController>(),
      ),
    ),
    // KH & NCC: các route cụ thể khai báo TRƯỚC ShellRoute(StoreShell) để khớp
    // trước `/partner/:partnerId` (route con của tab, xem nhánh KH & NCC bên dưới).
    GoRoute(
      path: '/partner/new',
      name: 'partner.new',
      builder: (context, state) {
        final partnerType =
            state.extra is PartnerType ? state.extra as PartnerType : PartnerType.person;
        return PartnerCreatePage(
          partnerType: partnerType,
          repository: getIt<PartnerRepository>(),
          onCreated: (partnerId) {
            if (!context.mounted) return;
            if (context.canPop()) {
              // Return id to PartnerListPage so it can refresh before handoff.
              context.pop(partnerId);
            } else {
              // Mở thẳng URL (web): không có danh sách bên dưới → mở hồ sơ vừa tạo.
              context.go('/partner/$partnerId');
            }
          },
          onOpenExisting: (partnerId) {
            if (context.mounted) {
              context.pushReplacement('/partner/$partnerId');
            }
          },
          onExit: () => context.go('/partner'),
        );
      },
    ),
    GoRoute(
      path: '/partner/:partnerId/view',
      name: 'partner.view',
      builder: (context, state) {
        if (!_hasTenantPermission(PartnerPermissions.view)) {
          return _permissionDeniedScaffold(
            context,
            message: 'Bạn không có quyền xem đối tác',
          );
        }
        final partnerId = state.pathParameters['partnerId']!;
        return ColoredBox(
          color: context.vColors.background,
          child: VContentWidth(
            child: PartnerDetailPage(
              key: ValueKey(partnerId),
              partnerId: partnerId,
              repository: getIt<PartnerRepository>(),
              customerSection: (ctx, dto, layout) =>
                  CustomerReceivableSummaryCard(
                    customerId: dto.partnerId,
                    layout: layout,
                  ),
              supplierSections: null,
              onMutated: null,
            ),
          ),
        );
      },
    ),
    receivableCustomerViewRoute(hasPermission: _hasTenantPermission),
    GoRoute(
      path: '/partner/:partnerId/edit',
      name: 'partner.edit',
      builder: (context, state) {
        final partnerId = state.pathParameters['partnerId']!;
        return PartnerCreatePage.edit(
          partnerId: partnerId,
          partnerType: state.extra is PartnerType ? state.extra as PartnerType : null,
          repository: getIt<PartnerRepository>(),
          onUpdated: (id) {
            if (!context.mounted) return;
            if (context.canPop()) {
              context.pop(true);
            } else {
              context.go('/partner/$id');
            }
          },
          onOpenExisting: (existingId) {
            if (context.mounted) {
              context.pushReplacement('/partner/$existingId');
            }
          },
          onExit: () => context.go('/partner/$partnerId'),
        );
      },
    ),
    GoRoute(
      path: '/partner/:partnerId/transform',
      name: 'partner.transform',
      // Thiếu `extra` (vd. Forward/Back của trình duyệt) → về hồ sơ. Dùng
      // redirect thay vì `go` trong builder để không dựng hai bản nhánh tab
      // cùng lúc (Duplicate GlobalKey).
      redirect: (context, state) => state.extra is PartnerDetailDto
          ? null
          : '/partner/${state.pathParameters['partnerId']}',
      builder: (context, state) {
        final partner = state.extra as PartnerDetailDto;
        return PartnerTransformPage(
          partner: partner,
          repository: getIt<PartnerRepository>(),
        );
      },
    ),
    GoRoute(
      path: '/partner/:partnerId/history',
      name: 'partner.history',
      builder: (context, state) {
        final partnerId = state.pathParameters['partnerId']!;
        final partnerName = state.extra as String? ?? 'Đối tác';
        return PartnerChangeHistoryPage(
          partnerId: partnerId,
          partnerName: partnerName,
          repository: getIt<PartnerRepository>(),
        );
      },
    ),
    GoRoute(
      path: '/partner/:partnerId/contacts',
      name: 'partner.contacts',
      builder: (context, state) {
        final partnerId = state.pathParameters['partnerId']!;
        return PartnerContactsPage(
          partnerId: partnerId,
          repository: getIt<PartnerRepository>(),
        );
      },
    ),
    GoRoute(
      path: '/partner/:partnerId/contacts/new',
      name: 'partner.contacts.new',
      builder: (context, state) {
        final partnerId = state.pathParameters['partnerId']!;
        final args = PartnerContactFormArgs.fromExtra(state.extra);
        return PartnerContactFormPage(
          partnerId: partnerId,
          contact: args.contact,
          organizationName: args.organizationName,
          repository: getIt<PartnerRepository>(),
        );
      },
    ),
    GoRoute(
      path: '/partner/:partnerId/contacts/select',
      name: 'partner.contacts.select',
      builder: (context, state) {
        final partnerId = state.pathParameters['partnerId']!;
        final extra = state.extra;
        final args = switch (extra) {
          PartnerContactSelectArgs a => a,
          List<String> ids => PartnerContactSelectArgs(excludePersonPartnerIds: ids),
          _ => const PartnerContactSelectArgs(),
        };
        return PartnerContactSelectPage(
          partnerId: partnerId,
          repository: getIt<PartnerRepository>(),
          excludePersonPartnerIds: args.excludePersonPartnerIds,
          organizationName: args.organizationName,
        );
      },
    ),
    GoRoute(
      path: '/partner/:partnerId/contacts/:contactId/edit',
      name: 'partner.contacts.edit',
      builder: (context, state) {
        final partnerId = state.pathParameters['partnerId']!;
        final contactId = state.pathParameters['contactId']!;
        final args = PartnerContactFormArgs.fromExtra(state.extra);
        return PartnerContactFormPage(
          partnerId: partnerId,
          contactId: contactId,
          contact: args.contact,
          organizationName: args.organizationName,
          repository: getIt<PartnerRepository>(),
        );
      },
    ),
    GoRoute(
      path: '/ask',
      name: 'assistant.ask',
      builder: (context, state) => buildAskAssistantRoutePage(state, _newAskAssistantCubit),
    ),
    // Sau bán (đổi trả, xem trước bản in): ngoài StoreShell như chi tiết đơn `/orders/:orderId`.
    // Để trong khung thì push từ chi tiết đơn làm go_router nhân bản khung
    // (`!keyReservation.contains(key)`).
    ..._salesPostSaleRoutes,
    // Sản phẩm: các route độc lập / toàn màn khai báo TRƯỚC ShellRoute(StoreShell)
    GoRoute(
      path: '/products/items/new',
      name: 'products.items.new',
      builder: (context, state) => const ProductGuidedCreatePage(),
    ),
    GoRoute(
      path: '/products/items/:productId/view',
      name: 'products.items.view',
      builder: (context, state) {
        final productId = state.pathParameters['productId']!;
        final initial = state.extra is ProductListItemModel
            ? state.extra as ProductListItemModel
            : null;
        return ProductControlCenterPage(
          productId: productId,
          initialProduct: initial,
        );
      },
      routes: _productSubroutes(view: true),
    ),
    ShellRoute(
      builder: (context, state, child) => StoreShell(child: child),
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return ErpTabScaffold(navigationShell: navigationShell);
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/',
                  name: 'dashboard',
                  builder: (context, state) => HomeTabPage(
                    repository: getIt<HomeRepository>(),
                    // Cuộc trò chuyện sống cùng Trang chủ (indexedStack); ⤢ đưa cubit sang /ask.
                    askScope: (child) => BlocProvider(
                      create: (_) => _newAskAssistantCubit(),
                      child: child,
                    ),
                    askPanel: (homeContext, {required wide, required onClose}) =>
                        BlocProvider.value(
                          value: homeContext.read<AskAssistantCubit>(),
                          child: AssistantChatPanel(wide: wide, onClose: onClose),
                        ),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: SalesNav.ordersList,
                  name: SalesNav.ordersListName,
                  builder: (context, state) => const SalesOrderListPage(),
                  routes: [
                    GoRoute(
                      path: ':orderId',
                      name: 'sales.orders.detail',
                      parentNavigatorKey: rootNavigatorKey,
                      pageBuilder: (context, state) =>
                          buildSalesOrderDetailRoutePage(state),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                ShellRoute(
                  builder: (context, state, child) {
                    final productId = state.pathParameters['productId'];
                    return ProductAreaShell(
                      selectedId: productId,
                      child: child,
                    );
                  },
                  routes: [
                    GoRoute(
                      path: '/products/items',
                      name: 'products.items',
                      builder: (context, state) {
                        // Web rộng: danh sách do ProductAreaShell dựng.
                        if (isWideLayout(context)) return const SizedBox.shrink();
                        return ProductCatalogTabPage(
                          cubit: context.read<ProductListCubit>(),
                        );
                      },
                      routes: [
                        GoRoute(
                          path: ':productId',
                          name: 'products.items.pcc',
                          builder: (context, state) {
                            final productId = state.pathParameters['productId']!;
                            final initial = state.extra is ProductListItemModel
                                ? state.extra as ProductListItemModel
                                : (state.extra is ProductControlCenterRouteArgs
                                    ? (state.extra as ProductControlCenterRouteArgs).product
                                    : null);
                            final listCubit = context.read<ProductListCubit>();
                            return ProductControlCenterPage(
                              key: ValueKey(productId),
                              productId: productId,
                              initialProduct: initial,
                              onMutated: () => listCubit.fetchProducts(isRefresh: true),
                            );
                          },
                          routes: _productSubroutes(),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                ShellRoute(
                  builder: (context, state, child) {
                    if (!_hasTenantPermission(PartnerPermissions.view)) {
                      return const PartnerNoPermissionView();
                    }
                    return PartnerAreaShell(
                      child: child,
                    );
                  },
                  routes: [
                    GoRoute(
                      path: '/partner',
                      name: 'partner.list',
                      builder: (context, state) {
                        return PartnerListPage(
                          cubit: context.read<PartnerListCubit>(),
                        );
                      },
                      routes: [
                        GoRoute(
                          path: ':partnerId',
                          name: 'partner.detail',
                          builder: (context, state) {
                            final partnerId = state.pathParameters['partnerId']!;
                            final showCreateSuccessToast =
                                state.uri.queryParameters['created'] == '1';
                            final showTransformSuccessToast =
                                state.uri.queryParameters['transformed'] == '1';
                            final listCubit = context.read<PartnerListCubit>();
                            return PartnerDetailPage(
                              key: ValueKey(partnerId),
                              partnerId: partnerId,
                              repository: getIt<PartnerRepository>(),
                              showCreateSuccessToast: showCreateSuccessToast,
                              showTransformSuccessToast: showTransformSuccessToast,
                              onMutated: () => listCubit.fetchPartners(isRefresh: true),
                              customerSection: (ctx, dto, layout) =>
                                  CustomerReceivableSummaryCard(
                                    customerId: dto.partnerId,
                                    layout: layout,
                                  ),
                              supplierSections: (ctx, dto, layout) => [
                                SupplierProgramsSection(
                                  partnerId: dto.partnerId,
                                  layout: layout,
                                ),
                                ReceiptHistorySection(
                                  supplierId: dto.partnerId,
                                  repository: getIt<GoodsReceiptRepository>(),
                                  layout: layout,
                                  onViewAll: () => ctx.push(
                                    '/warehouse/receipts?supplier_id=${dto.partnerId}',
                                  ),
                                  onOpenReceipt: (id) =>
                                      ctx.push('/warehouse/receipts/$id'),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/more',
                  name: 'more',
                  builder: (context, state) => BlocBuilder<SessionController, SessionState>(
                    builder: (context, session) => Scaffold(
                      appBar: const VAppBar(title: 'Thêm', showBackButton: false),
                      body: MorePage(tenantBlocked: session.isBlocked),
                    ),
                  ),
                ),
                ...warehouseHubRoutes(),
              ],
            ),
          ],
        ),
    inventoryRedirectRoute(),
    ...stockPolicyRoutes(),
    ...stockRoutes(),
    ...supplierProgramRoutes(),
    ...goodsReceiptRoutes(),
    ...stocktakeRoutes(),
    ...costingRoutes(),
    ...reportsRoutes(),
    ...receivableRoutes(hasPermission: _hasTenantPermission),
    GoRoute(
      path: '/more/settings',
      name: 'more.settings',
      builder: (context, state) => SystemSettingsPage(
        canEditPaymentAccount: getIt<SessionController>().isOwner,
      ),
    ),
    GoRoute(
      path: '/more/payment-account',
      name: 'more.payment-account',
      builder: (context, state) {
        if (!getIt<SessionController>().isOwner) {
          return _permissionDeniedScaffold(
            context,
            message: 'Chỉ chủ cửa hàng được sửa tài khoản nhận tiền',
          );
        }
        return PaymentAccountPage(repository: getIt<PaymentAccountRepository>());
      },
    ),
    GoRoute(
      path: '/more/users-and-roles',
      name: 'more.users-and-roles',
      builder: (context, state) => UsersAndRolesPage(
        session: getIt<SessionController>(),
      ),
    ),
    GoRoute(
      path: '/more/users/invitation-detail',
      redirect: (context, state) => '/more/users',
    ),
    GoRoute(
      path: '/more/users/member-detail',
      redirect: (context, state) => '/more/users',
    ),
    GoRoute(
      path: '/more/users/select-role',
      name: 'more.users.select-role',
      redirect: (context, state) => '/more/users-and-roles',
    ),
    GoRoute(
      path: '/more/users/preview-role-change',
      name: 'more.users.preview-role-change',
      redirect: (context, state) => '/more/users-and-roles',
    ),
    ShellRoute(
      builder: (context, state, child) {
        if (!_hasTenantPermission(IamPermissions.memberView)) {
          return _permissionDeniedScaffold(
            context,
            message: 'Bạn không có quyền xem thành viên',
          );
        }
        return UsersAreaShell(child: child);
      },
      routes: [
        GoRoute(
          path: '/more/users',
          name: 'more.users',
          builder: (context, state) {
            return OrganizationUsersPage(
              cubit: context.read<OrganizationUsersCubit>(),
              canInvite: _hasTenantPermission(IamPermissions.memberInvite),
            );
          },
          routes: [
            // Phải nằm trong khung Người dùng: gửi xong trang này push chi tiết lời mời;
            // để ngoài khung thì go_router nhân bản khung, trùng pageKey (màn đỏ).
            GoRoute(
              path: 'invite',
              name: 'more.users.invite',
              builder: (context, state) => OrganizationInviteMemberPage(
                session: getIt<SessionController>(),
                invitations: getIt<InvitationRepository>(),
              ),
            ),
            GoRoute(
              path: 'invitations/:invitationId',
              name: 'more.users.invitation-detail',
              builder: (context, state) {
                final invitationId = state.pathParameters['invitationId'];
                if (invitationId == null || invitationId.isEmpty) {
                  return _permissionDeniedScaffold(
                    context,
                    message: 'Thiếu mã lời mời',
                  );
                }
                return OrganizationInvitationDetailPage(
                  invitationId: invitationId,
                  invitations: getIt<InvitationRepository>(),
                  onMutated: () =>
                      context.read<OrganizationUsersCubit>().refreshActiveTab(),
                );
              },
            ),
            GoRoute(
              path: 'members/:membershipId',
              name: 'more.users.member-detail',
              builder: (context, state) {
                final membershipId = state.pathParameters['membershipId'];
                if (membershipId == null || membershipId.isEmpty) {
                  return _permissionDeniedScaffold(
                    context,
                    message: 'Thiếu mã thành viên',
                  );
                }
                return OrganizationMemberDetailPage(
                  membershipId: membershipId,
                  members: getIt<MemberRepository>(),
                  onMutated: () =>
                      context.read<OrganizationUsersCubit>().refreshActiveTab(),
                );
              },
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/more/roles/detail',
      name: 'more.roles.detail',
      redirect: (context, state) => '/more/roles',
    ),
    ShellRoute(
      builder: (context, state, child) {
        if (!getIt<SessionController>().isOwner) {
          return _permissionDeniedScaffold(
            context,
            message: 'Bạn không có quyền xem vai trò',
          );
        }
        return RolesAreaShell(child: child);
      },
      routes: [
        GoRoute(
          path: '/more/roles',
          name: 'more.roles',
          builder: (context, state) => OrganizationRolesPage(
            cubit: context.read<RolesCubit>(),
          ),
          routes: [
            GoRoute(
              path: ':code',
              name: 'more.roles.code',
              builder: (context, state) {
                if (!getIt<SessionController>().isOwner) {
                  return _permissionDeniedScaffold(
                    context,
                    message: 'Bạn không có quyền xem vai trò',
                  );
                }
                final extra = state.extra;
                if (extra is RoleUiModel) {
                  return OrganizationRoleDetailPage(role: extra);
                }
                return OrganizationRoleDetailPage(
                  code: state.pathParameters['code'],
                  invitations: getIt<InvitationRepository>(),
                  members: getIt<MemberRepository>(),
                  cubit: context.read<RolesCubit>(),
                );
              },
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/more/audit-logs/detail',
      redirect: (context, state) => '/more/audit-logs',
    ),
    ShellRoute(
      builder: (context, state, child) {
        if (!_hasTenantPermission(IamPermissions.tenantAuditView)) {
          return _permissionDeniedScaffold(
            context,
            message: 'Bạn không có quyền xem lịch sử quản trị',
          );
        }
        return AuditAreaShell(child: child);
      },
      routes: [
        GoRoute(
          path: '/more/audit-logs',
          name: 'more.audit-logs',
          builder: (context, state) => OrganizationAuditLogsPage(
            cubit: context.read<TenantAuditLogsCubit>(),
          ),
          routes: [
            GoRoute(
              path: ':auditLogId',
              name: 'more.audit-logs.detail',
              builder: (context, state) {
                final auditLogId = state.pathParameters['auditLogId'];
                if (auditLogId == null ||
                    auditLogId.isEmpty ||
                    auditLogId == 'detail') {
                  return _permissionDeniedScaffold(
                    context,
                    message: 'Thiếu mã nhật ký',
                  );
                }
                return AuditLogDetailPage(
                  auditLogId: auditLogId,
                  auditLogs: getIt<AuditLogRepository>(),
                );
              },
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/more/my-account',
      name: 'more.my-account',
      builder: (context, state) => MyAccountPage(
        accountRepository: getIt<AccountRepository>(),
        authRepository: getIt<AuthRepository>(),
        session: getIt<SessionController>(),
        onLogout: () async {
          try {
            final result = await getIt<SessionController>().signOut();
            if (!context.mounted) return;
            if (!result.localCleared) {
              VToast.show(
                context,
                title: 'Đăng xuất thất bại',
                message: 'Không thể đóng phiên trên máy.',
                type: VToastType.danger,
              );
              return;
            }
            if (!result.remoteSucceeded) {
              VToast.show(
                context,
                title: 'Cảnh báo',
                message: 'Phiên trên máy đã đóng; máy chủ chưa xác nhận đăng xuất',
                type: VToastType.warning,
              );
            }
            context.go('/login');
          } on AppException catch (error) {
            if (!context.mounted) return;
            VToast.show(
              context,
              title: 'Đăng xuất thất bại',
              message: error.userMessage(),
              type: VToastType.danger,
            );
          }
        },
      ),
    ),
    GoRoute(
      path: '/more/my-account/edit',
      name: 'more.my-account.edit',
      builder: (context, state) => EditMyAccountPage(
        accountRepository: getIt<AccountRepository>(),
      ),
    ),
    GoRoute(
      path: '/more/my-account/reset-password',
      name: 'more.my-account.reset-password',
      builder: (context, state) => ResetPasswordPage(
        authRepository: getIt<AuthRepository>(),
      ),
    ),
    GoRoute(
      path: '/more/organization-profile',
      name: 'more.organization-profile',
      builder: (context, state) {
        if (!_hasTenantPermission(IamPermissions.tenantView)) {
          return _permissionDeniedScaffold(
            context,
            message: 'Bạn không có quyền xem hồ sơ tổ chức',
          );
        }
        return OrganizationProfilePage(
          organizationRepository: getIt<OrganizationRepository>(),
        );
      },
    ),
    GoRoute(
      path: '/more/organization-profile/edit',
      name: 'more.organization-profile.edit',
      builder: (context, state) {
        final cubit = state.extra is OrganizationProfileCubit
            ? state.extra! as OrganizationProfileCubit
            : null;
        if (cubit != null) {
          return OrganizationEditProfilePage(cubit: cubit);
        }
        return OrganizationEditProfilePage(
          organizationRepository: getIt<OrganizationRepository>(),
        );
      },
    ),
    GoRoute(
      path: '/more/organization-profile/legal',
      name: 'more.organization-profile.legal',
      builder: (context, state) {
        final cubit = state.extra is OrganizationProfileCubit
            ? state.extra! as OrganizationProfileCubit
            : null;
        if (cubit != null) {
          return OrganizationLegalProfileFormPage(cubit: cubit);
        }
        return OrganizationLegalProfileFormPage(
          organizationRepository: getIt<OrganizationRepository>(),
        );
      },
    ),
    ...einvoiceSettingsRoutes(
      repository: () => getIt<EInvoiceConfigurationRepository>(),
      hasPermission: (p) => getIt<SessionController>().hasPermission(p),
    ),
    // Sales typed routes còn lại ($appRoutes trừ _salesPostSaleRoutes ở cấp gốc).
    $salesDraftShellRoute,
    $salesCheckoutRoute,
    $salesResultRoute,
    // Q1: Giữ đường cũ `/sales/orders/:orderId` chuyển hướng sang `/orders/:orderId`.
    GoRoute(
      path: '/sales/orders/:orderId',
      redirect: (_, s) => '/orders/${s.pathParameters['orderId']}',
    ),
    ...productSettingsRoutes(),

    // ── Pricing (TH-04 EP02) ──
    GoRoute(
      path: '/pricing',
      name: 'pricing.list',
      builder: (context, state) => const PricingListPage(),
      routes: [
        GoRoute(
          path: 'new',
          name: 'pricing.new',
          parentNavigatorKey: rootNavigatorKey,
          onExit: PricingLeaveGuard.onExit,
          pageBuilder: (context, state) => PricingSubroutePage<void>(
            key: state.pageKey,
            maxWidth: 640, // t4.css:542
            maxHeightFactor: 0.92, // t4.css:544
            hideWhenCovered: true,
            child: PricingFormPage(
              returnCreatedToCaller: state.extra == true,
            ),
          ),
        ),
        // T4-F4 Q20: giữ 3 route cũ chỉ để chuyển hướng từ dấu trang / lịch sử.
        GoRoute(
          path: 'pick-customer',
          redirect: (_, _) => '/pricing/new',
        ),
        GoRoute(
          path: 'pick-product',
          redirect: (_, _) => '/pricing/new',
        ),
        GoRoute(
          path: 'pick-unit/:productId',
          redirect: (_, _) => '/pricing/new',
        ),
        GoRoute(
          path: ':ruleId',
          name: 'pricing.detail',
          parentNavigatorKey: rootNavigatorKey,
          pageBuilder: (context, state) {
            final ruleId = state.pathParameters['ruleId']!;
            return PricingSubroutePage<void>(
              key: state.pageKey,
              maxWidth: 760,
              maxHeightFactor: 0.92,
              hideWhenCovered: true,
              child: PricingDetailPage(
                ruleId: ruleId,
                arrival: switch (state.extra) {
                  final PricingDetailArrival a => a,
                  _ => null,
                },
              ),
            );
          },
          routes: [
            GoRoute(
              path: 'edit',
              name: 'pricing.edit',
              parentNavigatorKey: rootNavigatorKey,
              onExit: PricingLeaveGuard.onExit,
              pageBuilder: (context, state) => PricingSubroutePage<void>(
                key: state.pageKey,
                maxWidth: 640, // t4.css:542
                maxHeightFactor: 0.92, // t4.css:544
                hideWhenCovered: true,
                child: PricingFormPage(
                  ruleId: state.pathParameters['ruleId']!,
                  initialRule: state.extra as CustomerPriceRuleDetailDto?,
                ),
              ),
            ),
            GoRoute(
              path: 'history',
              name: 'pricing.history',
              parentNavigatorKey: rootNavigatorKey,
              pageBuilder: (context, state) {
                final ruleId = state.pathParameters['ruleId']!;
                return PricingSubroutePage<void>(
                  key: state.pageKey,
                  maxWidth: 1080,
                  maxHeightFactor: 0.92,
                  child: PricingHistoryPage(ruleId: ruleId),
                );
              },
            ),
          ],
        ),
      ],
    ),
      ],
    ),
  ],
);

List<RouteBase> get _salesPostSaleRoutes => [
  $salesReturnNewRoute,
  $salesReturnSettleRoute,
  $salesReturnResultRoute,
  $salesReturnDetailRoute,
  $salesOrderPreviewRoute,
  $salesReturnPreviewRoute,
];

bool _hasTenantPermission(String code) {
  return getIt<SessionController>().hasPermission(code);
}

AskAssistantCubit _newAskAssistantCubit() => AskAssistantCubit(
  repository: getIt<AssistantRepository>(),
  tenantId: () => getIt<SessionController>().requireTenantId(),
);

/// `/ask`: dùng lại cubit của khung chat Trang chủ khi được đưa qua `extra` (⤢, 10-8b),
/// không thì tạo cuộc trò chuyện mới.
Widget buildAskAssistantRoutePage(GoRouterState state, AskAssistantCubit Function() create) {
  final extra = state.extra;
  return _AskAssistantRoute(shared: extra is AskAssistantCubit ? extra : null, create: create);
}

/// Giữ cubit theo vòng đời màn: nút Back của trình duyệt dựng lại màn từ lịch sử và làm mất
/// `extra`, nên cuộc trò chuyện đang mở không được phụ thuộc vào `extra` ở mỗi lần build.
class _AskAssistantRoute extends StatefulWidget {
  const _AskAssistantRoute({required this.shared, required this.create});

  final AskAssistantCubit? shared;
  final AskAssistantCubit Function() create;

  @override
  State<_AskAssistantRoute> createState() => _AskAssistantRouteState();
}

class _AskAssistantRouteState extends State<_AskAssistantRoute> {
  /// Cubit màn tự tạo (phải tự đóng); cubit từ `extra` thuộc về Trang chủ.
  AskAssistantCubit? _owned;
  late AskAssistantCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = _usableShared ?? _createOwned();
  }

  @override
  void didUpdateWidget(_AskAssistantRoute oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_cubit.isClosed) _cubit = _usableShared ?? _createOwned();
  }

  @override
  void dispose() {
    _owned?.close();
    super.dispose();
  }

  AskAssistantCubit? get _usableShared {
    final shared = widget.shared;
    return shared == null || shared.isClosed ? null : shared;
  }

  AskAssistantCubit _createOwned() => _owned = widget.create();

  @override
  Widget build(BuildContext context) =>
      BlocProvider.value(value: _cubit, child: const AskAssistantPage());
}

Widget _permissionDeniedScaffold(
  BuildContext context, {
  required String message,
}) {
  return Scaffold(
    appBar: const VAppBar(title: 'Không có quyền', showBackButton: true),
    body: Center(
      child: VEmptyState(
        child: VEmptyHeader(
          children: [
            const VEmptyMedia(icon: VIcons.error),
            VEmptyTitle(message),
          ],
        ),
      ),
    ),
  );
}

List<RouteBase> productSettingsRoutes({
  GlobalKey<NavigatorState>? parentNavigatorKey,
}) {
  final navKey = parentNavigatorKey ?? rootNavigatorKey;
  return [
    ShellRoute(
      builder: (context, state, child) =>
          ProductSettingsAreaShell(child: child),
      routes: [
        GoRoute(
          path: '/more/product-settings',
          name: 'more.product-settings',
          builder: (context, state) => const ProductSettingsPage(),
          routes: [
            GoRoute(
              path: 'store-price-rule',
              name: 'more.product-settings.store-price-rule',
              builder: (context, state) => const StorePriceRuleSettingsPage(),
              routes: [
                GoRoute(
                  path: 'edit',
                  name: 'more.product-settings.store-price-rule.edit',
                  parentNavigatorKey: navKey,
                  onExit: ProductLeaveGuard.onExit,
                  pageBuilder: (context, state) => ProductSubroutePage(
                    key: state.pageKey,
                    maxWidth: 600,
                    child: const ProductSettingsCubitsScope(
                      child: EditStorePriceRulePage(),
                    ),
                  ),
                ),
                GoRoute(
                  path: 'history',
                  name: 'more.product-settings.store-price-rule.history',
                  parentNavigatorKey: navKey,
                  pageBuilder: (context, state) => ProductSubroutePage(
                    key: state.pageKey,
                    maxWidth: 760,
                    child: const ProductSettingsCubitsScope(
                      child: StorePriceRuleChangeHistoryPage(),
                    ),
                  ),
                ),
              ],
            ),
            GoRoute(
              path: 'custom-fields',
              name: 'more.product-settings.custom-fields',
              builder: (context, state) => const CustomFieldGroupsPage(),
              routes: [
                GoRoute(
                  path: 'upsert-group',
                  name: 'more.product-settings.custom-fields.upsert-group',
                  parentNavigatorKey: navKey,
                  onExit: ProductLeaveGuard.onExit,
                  redirect: (context, state) {
                    final gid = state.uri.queryParameters['groupId'];
                    if (gid != null && gid.isNotEmpty) {
                      return '/more/product-settings/custom-fields/$gid/edit';
                    }
                    return null;
                  },
                  pageBuilder: (context, state) => ProductSubroutePage(
                    key: state.pageKey,
                    maxWidth: 600,
                    child: const ProductSettingsCubitsScope(
                      child: UpsertCustomFieldGroupPage(),
                    ),
                  ),
                ),
                GoRoute(
                  path: ':groupId',
                  name: 'more.product-settings.custom-fields.detail',
                  builder: (context, state) => CustomFieldGroupDetailPage(
                    groupId: state.pathParameters['groupId']!,
                  ),
                  routes: [
                    GoRoute(
                      path: 'edit',
                      name: 'more.product-settings.custom-fields.edit-group',
                      parentNavigatorKey: navKey,
                      onExit: ProductLeaveGuard.onExit,
                      pageBuilder: (context, state) => ProductSubroutePage(
                        key: state.pageKey,
                        maxWidth: 600,
                        child: ProductSettingsCubitsScope(
                          child: UpsertCustomFieldGroupPage(
                            initialGroupId: state.pathParameters['groupId']!,
                          ),
                        ),
                      ),
                    ),
                    GoRoute(
                      path: 'upsert-field',
                      name: 'more.product-settings.custom-fields.upsert-field',
                      parentNavigatorKey: navKey,
                      onExit: ProductLeaveGuard.onExit,
                      pageBuilder: (context, state) => ProductSubroutePage(
                        key: state.pageKey,
                        maxWidth: 600,
                        child: ProductSettingsCubitsScope(
                          child: UpsertCustomFieldPage(
                            groupId: state.pathParameters['groupId']!,
                            initialFieldId:
                                state.uri.queryParameters['fieldId'],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ];
}
