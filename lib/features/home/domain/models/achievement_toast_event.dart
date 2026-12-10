import 'package:idle_laboratory/core/enums/achievement_id.dart';

enum AchievementToastKind { unlocked, progress }

/// UI payload for the Steam-style achievement toast overlay.
class AchievementToastEvent {
  const AchievementToastEvent({
    required this.id,
    required this.kind,
    required this.tierProgress,
    required this.tierCount,
  });

  final AchievementId id;
  final AchievementToastKind kind;
  final int tierProgress;
  final int tierCount;

  bool get showProgressBar => tierCount > 1;
}
