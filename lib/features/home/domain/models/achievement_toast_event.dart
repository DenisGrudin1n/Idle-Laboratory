import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idle_laboratory/core/enums/achievement_id.dart';

part 'achievement_toast_event.freezed.dart';

enum AchievementToastKind { unlocked, progress }

/// UI payload for the Steam-style achievement toast overlay.
@freezed
abstract class AchievementToastEvent with _$AchievementToastEvent {
  const factory AchievementToastEvent({
    required AchievementId id,
    required AchievementToastKind kind,
    required int tierProgress,
    required int tierCount,
  }) = _AchievementToastEvent;

  const AchievementToastEvent._();

  bool get showProgressBar => tierCount > 1;
}
