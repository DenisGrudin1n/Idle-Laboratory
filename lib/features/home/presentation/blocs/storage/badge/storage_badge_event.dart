part of 'storage_badge_bloc.dart';

@freezed
abstract class StorageBadgeEvent with _$StorageBadgeEvent {
  const factory StorageBadgeEvent.showMaterial({
    required ResearchMaterialId materialId,
    required int timestamp,
  }) = _ShowMaterial;
}
