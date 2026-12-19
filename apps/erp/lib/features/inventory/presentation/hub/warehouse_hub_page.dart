import 'package:erp/core/config/wide_layout.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../data/hub/warehouse_hub_repository.dart';
import '../../data/hub/warehouse_hub_summary.dart';
import '../../logic/hub/warehouse_hub_cubit.dart';
import '../../logic/hub/warehouse_hub_state.dart';
import '../../logic/hub/warehouse_hub_view.dart';
import '../../logic/hub/warehouse_layout.dart';
import '../patterns/inventory_states.dart';
import 'warehouse_tabs.dart';

/// SCR-090: Home Kho iPhone — lưới 2 cột 6 thẻ (Q4, Q9, Q23; t7.css:2725-2736).
/// Khi kéo cửa sổ sang khổ rộng (>= 1024), tự chuyển hướng sang `/warehouse/stock`.
class WarehouseHubPage extends StatefulWidget {
  const WarehouseHubPage({super.key, this.cubit});

  final WarehouseHubCubit? cubit;

  @override
  State<WarehouseHubPage> createState() => _WarehouseHubPageState();
}

class _WarehouseHubPageState extends State<WarehouseHubPage> {
  late final WarehouseHubCubit _cubit;
  late final bool _internalCubit;
  bool _redirectScheduled = false;

  @override
  void initState() {
    super.initState();
    if (widget.cubit != null) {
      _cubit = widget.cubit!;
      _internalCubit = false;
      if (_cubit.state is WarehouseHubLoading) {
        _cubit.load();
      }
    } else {
      _cubit = WarehouseHubCubit(
        repository: getIt<WarehouseHubRepository>(),
      )..refresh();
      _internalCubit = true;
    }
  }

  @override
  void dispose() {
    if (_internalCubit) {
      _cubit.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = MediaQuery.sizeOf(context);
        if (warehouseUsesWebLayout(size)) {
          if (!_redirectScheduled) {
            _redirectScheduled = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              context.go('/warehouse/stock');
            });
          }
          return const SizedBox.shrink();
        }
        _redirectScheduled = false;

        final vColors = context.vColors;
        return BlocBuilder<WarehouseHubCubit, WarehouseHubState>(
          bloc: _cubit,
          builder: (context, state) {
            final subtitle = state is WarehouseHubLoaded
                ? warehouseHeadSubtitle(state.summary)
                : null;
            return Scaffold(
              backgroundColor: vColors.background,
              appBar: VAppBar(
                title: 'Kho',
                subtitle: subtitle,
                showBackButton: false,
                leading: hidesBackButton(context) ? null : IconButton(
                  icon: const VIcon(icon: VIcons.arrowLeft),
                  tooltip: 'Quay lại',
                  onPressed: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      GoRouter.of(context).go('/more');
                    }
                  },
                ),
              ),
              body: _buildBody(context, state),
            );
          },
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, WarehouseHubState state) {
    return switch (state) {
      WarehouseHubLoading() => const SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 24), // t7.css:2725
          child: InventoryLoading(
            blocks: [
              InventorySkeletonBlock.search,
              InventorySkeletonBlock.card,
              InventorySkeletonBlock.row,
              InventorySkeletonBlock.row,
            ],
          ),
        ),
      WarehouseHubError(:final message) => Center(
          child: Padding(
            padding: const EdgeInsets.all(VSpacing.space4),
            child: InventoryEmpty(
              title: 'Chưa tải được Kho',
              description: message,
              actionLabel: 'Thử lại',
              onAction: () => _cubit.load(),
            ),
          ),
        ),
      WarehouseHubLoaded(:final summary) => _buildLoaded(context, summary),
    };
  }

  Widget _buildLoaded(BuildContext context, WarehouseHubSummary summary) {
    const tabs = WarehouseTab.values;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), // t7.css:2725
      children: [
        _HubSearchButton(
          onTap: () => context.push('/warehouse/stock?focus=1'),
        ),
        if (!summary.activated) ...[
          const SizedBox(height: 12), // t7.css:2728
          VBanner(
            title: 'Kho chưa có hàng',
            tone: VComponentTone.info,
            description:
                'Tạo phiếu nhận đầu tiên để bắt đầu theo dõi tồn kho và biến động.',
            footer: VButton(
              label: 'Lập phiếu nhận',
              variant: VButtonVariant.primary,
              onPressed: () => context.push('/warehouse/receipts/new'),
            ),
          ),
        ],
        const SizedBox(height: 12), // t7.css:2729
        for (var i = 0; i < tabs.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 8), // t7.css:2729
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _HubTile(
                    key: Key('hub_tile_${tabs[i].name}'),
                    tab: tabs[i],
                    count: warehouseTabCount(tabs[i].name, summary),
                    subtitle: warehouseHubTileSubtitle(tabs[i].name, summary),
                    onTap: () => context.push(tabs[i].route),
                  ),
                ),
                const SizedBox(width: 8), // t7.css:2729
                if (i + 1 < tabs.length)
                  Expanded(
                    child: _HubTile(
                      key: Key('hub_tile_${tabs[i + 1].name}'),
                      tab: tabs[i + 1],
                      count: warehouseTabCount(tabs[i + 1].name, summary),
                      subtitle: warehouseHubTileSubtitle(
                        tabs[i + 1].name,
                        summary,
                      ),
                      onTap: () => context.push(tabs[i + 1].route),
                    ),
                  )
                else
                  const Expanded(child: SizedBox.shrink()),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _HubSearchButton extends StatelessWidget {
  const _HubSearchButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vColors = context.vColors;
    return Semantics(
      button: true,
      label: 'Tên, mã sản phẩm hoặc mã vạch',
      child: Material(
        color: VColors.neutral200, // t7.css:2726
        borderRadius: BorderRadius.circular(10), // t7.css:2726
        child: InkWell(
          key: const Key('hub_search'),
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            height: 40, // t7.css:2726
            padding: const EdgeInsets.symmetric(horizontal: 12), // t7.css:2726
            child: Row(
              children: [
                VIcon(
                  icon: VIcons.search,
                  size: 18, // t7.css:2727
                  color: vColors.textMuted,
                ),
                const SizedBox(width: 8), // t7.css:2726
                Expanded(
                  child: Text(
                    'Tên, mã sản phẩm hoặc mã vạch',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 14, // t7.css:2726 --sh-fs-md
                      height: 20 / 14,
                      fontWeight: FontWeight.w400, // t7.css:2726
                      color: vColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HubTile extends StatelessWidget {
  const _HubTile({
    super.key,
    required this.tab,
    required this.count,
    required this.subtitle,
    required this.onTap,
  });

  final WarehouseTab tab;
  final int count;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vColors = context.vColors;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.all(color: vColors.borderDefault), // t7.css:2730
        borderRadius: BorderRadius.circular(12), // t7.css:2730
      ),
      child: Material(
        color: vColors.surface, // t7.css:2730
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 120), // t7.css:2730
            child: Padding(
              // t7.css:2730 đệm 12 + viền 1 (viền vẽ foreground, không chiếm chỗ)
              padding: const EdgeInsets.all(13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12), // t7.css:2731 margin 8 + gap 4 (t7.css:2730)
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 32, // t7.css:2733
                          height: 32, // t7.css:2733
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F6EC), // t7.css:2733 primary-100 CSS
                            borderRadius: BorderRadius.circular(8), // t7.css:2733
                          ),
                          child: VIcon(
                            icon: tab.icon,
                            size: 18, // t7.css:2734
                            color: vColors.textBrand, // t7.css:2733
                          ),
                        ),
                        if (count > 0)
                          Container(
                            constraints: const BoxConstraints(minWidth: 24), // t7.css:2732
                            padding: const EdgeInsets.symmetric(horizontal: 8), // t7.css:2732
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF4D6), // t7.css:2732
                              borderRadius: BorderRadius.circular(12), // t7.css:2732
                            ),
                            child: Text(
                              '$count',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: VTypography.monoFontFamily,
                                fontFeatures: [FontFeature.tabularFigures()],
                                fontSize: 13, // t7.css:2732
                                height: 22 / 13, // t7.css:2732
                                fontWeight: FontWeight.w700, // t7.css:2732
                                color: Color(0xFF8A5A00), // t7.css:2732
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    tab.label,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 15, // t7.css:2735
                      height: 20 / 15, // t7.css:2735
                      fontWeight: FontWeight.w700, // t7.css:2735
                      color: vColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4), // t7.css:2730
                  Text(
                    subtitle,
                    style: VTypography.caption.copyWith(
                      fontSize: 12, // t7.css:2736
                      height: 16 / 12, // t7.css:2736
                      fontWeight: FontWeight.w400, // t7.css:2736
                      color: vColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
