part of 'statistics_expand_bloc.dart';

@freezed
abstract class StatisticsExpandState with _$StatisticsExpandState {
  const factory StatisticsExpandState({
    @Default(false) bool expanded,
  }) = _StatisticsExpandState;
}
