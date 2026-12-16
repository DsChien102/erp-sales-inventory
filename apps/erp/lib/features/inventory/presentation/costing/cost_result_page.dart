import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/costing/costing_repository.dart';
import 'package:erp/features/inventory/logic/costing/cost_result_view.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/presentation/costing/widgets/cost_result_dialog.dart';
import 'package:erp/features/inventory/presentation/costing/widgets/cost_result_slip.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_top_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// SCR-077: Kết quả công bố giá vốn (web hộp 560 trên tab, iPhone biên lai) — Q1, Q10.
class CostResultPage extends StatefulWidget {
  const CostResultPage({
    super.key,
    required this.runId,
    this.published = false,
    this.initialRun,
    this.onClose,
    this.onToCosting,
    this.onGrossProfit,
    this.onStockReport,
  });

  final String runId;
  final bool published;
  final CostRunView? initialRun;
  final VoidCallback? onClose;
  final VoidCallback? onToCosting;
  final ValueChanged<String>? onGrossProfit;
  final ValueChanged<String>? onStockReport;

  @override
  State<CostResultPage> createState() => _CostResultPageState();
}

class _CostResultPageState extends State<CostResultPage> {
  bool _loading = true;
  bool _error = false;
  bool _toastShown = false;
  CostRunView? _run;

  CostingRepository _resolveRepo() {
    try {
      return context.read<CostingRepository>();
    } catch (_) {
      return getIt<CostingRepository>();
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.initialRun != null) {
      _run = widget.initialRun;
      _loading = false;
      _maybeShowToast();
    } else {
      _load();
    }
  }

  void _maybeShowToast() {
    if (_toastShown || !widget.published) return;
    final current = _run;
    if (current == null || current.status != CostRunStatus.published) return;
    _toastShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (InventorySubrouteScope.maybeOf(context)?.isDialog ?? false) {
        showInventoryTopToast(context, message: publishedToast(current));
      }
    });
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      final run = await _resolveRepo().getRun(widget.runId);
      if (!mounted) return;
      setState(() {
        _run = run;
        _loading = false;
      });
      _maybeShowToast();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = true;
        _loading = false;
      });
    }
  }

  String _periodQuery() {
    final current = _run;
    if (current == null) return '';
    final from = DateTime(current.periodMonth.year, current.periodMonth.month, 1);
    final to = DateTime(current.periodMonth.year, current.periodMonth.month + 1, 0);
    final q = ReportPeriod(from: from, to: to).toQuery();
    if (q.isEmpty) return '';
    return '?${Uri(queryParameters: q).query}';
  }

  void _close() {
    if (widget.onClose != null) {
      widget.onClose!();
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go('/warehouse/costing');
    }
  }

  void _toCosting() {
    if (widget.onToCosting != null) {
      widget.onToCosting!();
      return;
    }
    context.go('/warehouse/costing');
  }

  void _grossProfit() {
    final path = '/warehouse/reports/gross-profit${_periodQuery()}';
    if (widget.onGrossProfit != null) {
      widget.onGrossProfit!(path);
      return;
    }
    context.go(path);
  }

  void _stockReport() {
    final path = '/warehouse/reports/stock${_periodQuery()}';
    if (widget.onStockReport != null) {
      widget.onStockReport!(path);
      return;
    }
    context.go(path);
  }

  @override
  Widget build(BuildContext context) {
    final isDialog = InventorySubrouteScope.maybeOf(context)?.isDialog ?? false;
    if (isDialog) {
      return CostResultDialog(
        loading: _loading,
        error: _error,
        run: _run,
        onClose: _close,
        onRetry: _load,
        onGrossProfit: _grossProfit,
        onStockReport: _stockReport,
      );
    }
    return CostResultSlip(
      loading: _loading,
      error: _error,
      run: _run,
      onClose: _close,
      onRetry: _load,
      onToCosting: _toCosting,
      onGrossProfit: _grossProfit,
      onStockReport: _stockReport,
    );
  }
}
