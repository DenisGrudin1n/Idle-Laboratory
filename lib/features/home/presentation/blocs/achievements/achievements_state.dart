part of 'achievements_bloc.dart';

/// Per-row UI model for the Achievements tab.
@freezed
abstract class AchievementListItem with _$AchievementListItem {
  const factory AchievementListItem({
    required AchievementDefinition definition,
    required int tierProgress,
    DateTime? unlockedAt,
  }) = _AchievementListItem;

  const AchievementListItem._();

  bool get isUnlocked => unlockedAt != null;

  int get clampedTierProgress {
    final max = definition.tierCount;
    if (tierProgress < 0) return 0;
    if (tierProgress > max) return max;
    return tierProgress;
  }
}

@freezed
abstract class AchievementsState with _$AchievementsState {
  const factory AchievementsState({
    required List<AchievementListItem> items,
    AchievementToastEvent? latestToast,
    @Default(0) int toastNonce,
  }) = _AchievementsState;

  const AchievementsState._();

  factory AchievementsState.fromProgress(
    AchievementsProgressModel progress, {
    AchievementToastEvent? latestToast,
    int toastNonce = 0,
  }) {
    final items = AchievementsCatalog.visible(includeDebug: kDebugMode)
        .map((definition) {
          final entry = progress.entries[definition.id.name];
          final unlockedMs = entry?.unlockedAtEpochMs;
          return AchievementListItem(
            definition: definition,
            unlockedAt: unlockedMs == null ? null : DateTime.fromMillisecondsSinceEpoch(unlockedMs),
            tierProgress: entry?.tierProgress ?? 0,
          );
        })
        .toList(growable: false);
    return AchievementsState(items: items, latestToast: latestToast, toastNonce: toastNonce);
  }

  int get unlockedCount => items.where((item) => item.isUnlocked).length;
  int get totalCount => items.length;
}
