import 'package:equatable/equatable.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_count_state.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_recount_view.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_rules.dart';

enum StocktakeRecountStatus { loading, loadError, ready, submitting }

class StocktakeRecountState extends Equatable {
  const StocktakeRecountState({
    this.status = StocktakeRecountStatus.loading,
    this.session,
    this.inputs = const {},
    this.reasons = const {},
    this.filter = StocktakeRecountFilter.varianceOnly,
    this.stateChangeKind,
    this.stateChangeStatus,
    this.submitError,
    this.submitErrorIsNetwork = false,
    this.navigatedStatus,
    this.navigatedFinished = false,
  });

  final StocktakeRecountStatus status;
  final StocktakeSession? session;
  final Map<String, String> inputs;
  final Map<String, StocktakeLossReason> reasons;
  final StocktakeRecountFilter filter;
  final StocktakeStateChangeKind? stateChangeKind;
  final StocktakeStatus? stateChangeStatus;
  final String? submitError;
  final bool submitErrorIsNetwork;
  final StocktakeStatus? navigatedStatus;
  final bool navigatedFinished;

  List<StocktakeLine> get varianceLines => (session?.lines ?? const [])
      .where((l) => l.needsRecount)
      .toList(growable: false);

  List<StocktakeLine> get matchedLines => (session?.lines ?? const [])
      .where((l) => !l.needsRecount)
      .toList(growable: false);

  List<StocktakeLine> get visibleLines => switch (filter) {
    StocktakeRecountFilter.varianceOnly => varianceLines,
    StocktakeRecountFilter.matched => matchedLines,
    StocktakeRecountFilter.all => [...varianceLines, ...matchedLines],
  };

  int get missingCount => varianceLines
      .where((l) => parseStocktakeCount(inputs[l.lineId] ?? '') == null)
      .length;

  StocktakeRecountState copyWith({
    StocktakeRecountStatus? status,
    StocktakeSession? session,
    Map<String, String>? inputs,
    Map<String, StocktakeLossReason>? reasons,
    StocktakeRecountFilter? filter,
    StocktakeStateChangeKind? stateChangeKind,
    bool clearStateChange = false,
    StocktakeStatus? stateChangeStatus,
    String? submitError,
    bool clearSubmitError = false,
    bool? submitErrorIsNetwork,
    StocktakeStatus? navigatedStatus,
    bool? navigatedFinished,
  }) {
    return StocktakeRecountState(
      status: status ?? this.status,
      session: session ?? this.session,
      inputs: inputs ?? this.inputs,
      reasons: reasons ?? this.reasons,
      filter: filter ?? this.filter,
      stateChangeKind:
          clearStateChange ? null : (stateChangeKind ?? this.stateChangeKind),
      stateChangeStatus:
          clearStateChange ? null : (stateChangeStatus ?? this.stateChangeStatus),
      submitError: clearSubmitError ? null : (submitError ?? this.submitError),
      submitErrorIsNetwork: clearSubmitError
          ? false
          : (submitErrorIsNetwork ?? this.submitErrorIsNetwork),
      navigatedStatus: navigatedStatus ?? this.navigatedStatus,
      navigatedFinished: navigatedFinished ?? this.navigatedFinished,
    );
  }

  @override
  List<Object?> get props => [
    status,
    session,
    inputs,
    reasons,
    filter,
    stateChangeKind,
    stateChangeStatus,
    submitError,
    submitErrorIsNetwork,
    navigatedStatus,
    navigatedFinished,
  ];
}
