part of 'statistics_expand_bloc.dart';

@freezed
abstract class StatisticsExpandEvent with _$StatisticsExpandEvent {
  const factory StatisticsExpandEvent.seed({required bool expanded}) = _Seed;
  const factory StatisticsExpandEvent.toggle() = _Toggle;
}
