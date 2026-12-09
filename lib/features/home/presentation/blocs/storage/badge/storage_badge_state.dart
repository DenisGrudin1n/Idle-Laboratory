part of 'storage_badge_bloc.dart';

@freezed
abstract class StorageBadgeState with _$StorageBadgeState {
  const factory StorageBadgeState({
    ResearchMaterialId? materialId,
    @Default(0) int timestamp,
  }) = _StorageBadgeState;
}
