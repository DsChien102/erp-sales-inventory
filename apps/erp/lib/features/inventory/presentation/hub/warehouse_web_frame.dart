import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../data/hub/warehouse_hub_repository.dart';
import '../../logic/hub/warehouse_hub_cubit.dart';
import '../../logic/hub/warehouse_hub_state.dart';
import '../../logic/hub/warehouse_hub_view.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_router_refresh.dart';
import 'warehouse_tabs.dart';

/// Khung trang Kho web (Q10, Q12; hub-web.js:30-54, t7.css:528, 1045-1057).
/// Khung sở hữu vùng cuộn; [child] không tự cuộn.
class WarehouseWebFrame extends StatefulWidget {
  const WarehouseWebFrame({
    super.key,
    required this.active,
    required this.child,
    this.stickyBottom,
  });

  final WarehouseTab active;
  final Widget child;
  final Widget? stickyBottom;

  @override
  State<WarehouseWebFrame> createState() => _WarehouseWebFrameState();
}

class _WarehouseWebFrameState extends State<WarehouseWebFrame>
    with InventoryRouterRefresh<WarehouseWebFrame> {
  late final WarehouseHubCubit _cubit;
  bool? _wasCurrent;

  @override
  void onRouteStackChanged() {
    _cubit.refresh();
  }

  @override
  void initState() {
    super.initState();
    _cubit = WarehouseHubCubit(repository: getIt<WarehouseHubRepository>())
      ..refresh();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isCurrent = ModalRoute.of(context)?.isCurrent;
    if (_wasCurrent == false && isCurrent == true) {
      _cubit.refresh();
    }
    _wasCurrent = isCurrent;
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vColors = context.vColors;

    return Material(
      color: vColors.background,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120), // t7.css:1045
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(32, 28, 32, 40), // t7.css:1045
                    child: BlocBuilder<WarehouseHubCubit, WarehouseHubState>(
                      bloc: _cubit,
                      builder: (context, state) {
                        final summary = state is WarehouseHubLoaded
                            ? state.summary
                            : null;
                        final subtitle = summary != null
                            ? warehouseHeadSubtitle(summary)
                            : null;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Đầu trang
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  'Kho',
                                  style: VTypography.headingH2.copyWith(
                                    fontSize: 22, // t7.css:1049
                                    height: 32 / 22, // t7.css:1049
                                    fontWeight: FontWeight.w700, // t7.css:1049
                                    color: vColors.textPrimary,
                                  ),
                                ),
                                if (subtitle != null) ...[
                                  const SizedBox(width: 12), // t7.css:1048
                                  Expanded(
                                    child: Text(
                                      subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: VTypography.bodySmall.copyWith(
                                        fontSize: 13, // t7.css:1050 --sh-fs-sm
                                        height: 20 / 13, // t7.css:1050
                                        fontWeight: FontWeight.w400, // t7.css:1050
                                        color: vColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            // Thanh tab
                            Container(
                              margin: const EdgeInsets.only(
                                top: 16, // t7.css:1051
                                bottom: 20, // t7.css:1051
                              ),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: vColors.borderStrong, // t7.css:1051
                                    width: 1,
                                  ),
                                ),
                              ),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    for (final tab in WarehouseTab.values) ...[
                                      if (tab != WarehouseTab.stock)
                                        const SizedBox(width: 4), // t7.css:1051
                                      _WarehouseTabButton(
                                        key: Key('warehouse_tab_${tab.name}'),
                                        tab: tab,
                                        isActive: tab == widget.active,
                                        count: summary != null
                                            ? warehouseTabCount(
                                                tab.name,
                                                summary,
                                              )
                                            : 0,
                                        onTap: () {
                                          if (tab == widget.active) return;
                                          context.go(tab.route);
                                        },
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            widget.child,
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
          ?widget.stickyBottom,
        ],
      ),
    );
  }
}

class _WarehouseTabButton extends StatefulWidget {
  const _WarehouseTabButton({
    super.key,
    required this.tab,
    required this.isActive,
    required this.count,
    required this.onTap,
  });

  final WarehouseTab tab;
  final bool isActive;
  final int count;
  final VoidCallback onTap;

  @override
  State<_WarehouseTabButton> createState() => _WarehouseTabButtonState();
}

class _WarehouseTabButtonState extends State<_WarehouseTabButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final vColors = context.vColors;
    final fg = widget.isActive
        ? vColors.textBrand
        : _hovered
            ? vColors.textPrimary
            : vColors.textSecondary;

    return Semantics(
      button: true,
      selected: widget.isActive,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: InkWell(
          onTap: widget.onTap,
          hoverColor: Colors.transparent,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12), // t7.css:1052
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    VIcon(
                      icon: widget.tab.icon,
                      size: 18, // t7.css:1053
                      color: fg,
                    ),
                    const SizedBox(width: 6), // t7.css:1052
                    Text(
                      widget.tab.label,
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 15, // t7.css:1052
                        height: 20 / 15, // t7.css:1052
                        fontWeight: FontWeight.w600, // t7.css:1052
                        color: fg,
                      ),
                    ),
                    if (widget.count > 0) ...[
                      const SizedBox(width: 6), // t7.css:1052
                      Container(
                        constraints: const BoxConstraints(minWidth: 20), // t7.css:1056
                        padding: const EdgeInsets.symmetric(horizontal: 6), // t7.css:1056
                        decoration: BoxDecoration(
                          color: vColors.warningBg, // t7.css:1056
                          borderRadius: BorderRadius.circular(999), // t7.css:1056
                        ),
                        child: Text(
                          '${widget.count}',
                          textAlign: TextAlign.center,
                          style: VTypography.caption.copyWith(
                            fontSize: 12, // t7.css:1056
                            height: 18 / 12, // t7.css:1056
                            fontWeight: FontWeight.w700, // t7.css:1056
                            color: vColors.warning, // t7.css:1056
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (widget.isActive)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: -1, // đè vạch borderStrong 1px (t7.css:1052)
                  child: Container(
                    height: 2, // t7.css:1052
                    color: vColors.primary, // t7.css:1055
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
