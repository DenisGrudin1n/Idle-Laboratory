part of 'rebuild_profiler_bloc.dart';

@freezed
abstract class RebuildProfilerState with _$RebuildProfilerState {
  const factory RebuildProfilerState({
    @Default(<String, int>{}) Map<String, int> counts,
  }) = _RebuildProfilerState;
}
