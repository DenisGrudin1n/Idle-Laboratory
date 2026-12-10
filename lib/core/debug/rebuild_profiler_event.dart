part of 'rebuild_profiler_bloc.dart';

@freezed
abstract class RebuildProfilerEvent with _$RebuildProfilerEvent {
  const factory RebuildProfilerEvent.started() = _Started;
  const factory RebuildProfilerEvent.countsUpdated(Map<String, int> counts) = _CountsUpdated;
}
