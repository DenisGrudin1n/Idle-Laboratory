import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idle_laboratory/core/bloc/safe_bloc.dart';
import 'package:injectable/injectable.dart';

part 'statistics_expand_event.dart';
part 'statistics_expand_state.dart';
part 'statistics_expand_bloc.freezed.dart';

/// Per-row expand/collapse for statistics breakdowns (factory via getIt).
@injectable
class StatisticsExpandBloc extends SafeBloc<StatisticsExpandEvent, StatisticsExpandState> {
  StatisticsExpandBloc() : super(const StatisticsExpandState()) {
    on<_Seed>((event, emit) => emit(StatisticsExpandState(expanded: event.expanded)));
    on<_Toggle>((event, emit) => emit(state.copyWith(expanded: !state.expanded)));
  }
}
