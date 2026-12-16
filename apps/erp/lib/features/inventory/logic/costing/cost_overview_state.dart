import 'package:equatable/equatable.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';

enum CostOverviewStatus { loading, ready, denied, error }

enum CostProgramsStatus { loading, ready, error }

enum CostRunFilter { todo, done }

class CostOverviewState extends Equatable {
  const CostOverviewState({
    this.status = CostOverviewStatus.loading,
    this.data,
    this.filter = CostRunFilter.todo,
    this.message,
    this.savingMethod = false,
    this.programs = const [],
    this.programsStatus = CostProgramsStatus.loading,
  });

  final CostOverviewStatus status;
  final CostOverview? data;
  final CostRunFilter filter;
  final String? message;
  final bool savingMethod;
  final List<ProgramRow> programs;
  final CostProgramsStatus programsStatus;

  CostOverviewState copyWith({
    CostOverviewStatus? status,
    CostOverview? data,
    CostRunFilter? filter,
    String? message,
    bool clearMessage = false,
    bool? savingMethod,
    List<ProgramRow>? programs,
    CostProgramsStatus? programsStatus,
  }) {
    return CostOverviewState(
      status: status ?? this.status,
      data: data ?? this.data,
      filter: filter ?? this.filter,
      message: clearMessage ? null : (message ?? this.message),
      savingMethod: savingMethod ?? this.savingMethod,
      programs: programs ?? this.programs,
      programsStatus: programsStatus ?? this.programsStatus,
    );
  }

  @override
  List<Object?> get props => [
        status,
        data,
        filter,
        message,
        savingMethod,
        programs,
        programsStatus,
      ];
}
