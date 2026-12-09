import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idle_laboratory/core/bloc/safe_bloc.dart';
import 'package:idle_laboratory/core/constants/achievements_catalog.dart';
import 'package:idle_laboratory/core/enums/achievement_id.dart';
import 'package:injectable/injectable.dart';

part 'achievements_event.dart';
part 'achievements_bloc.freezed.dart';

/// Per-row UI model. Unlock logic / persistence lands in a later pass.
class AchievementListItem {
  const AchievementListItem({
    required this.definition,
    required this.tierProgress,
    this.unlockedAt,
  });

  final AchievementDefinition definition;
  final DateTime? unlockedAt;

  /// Completed tiers toward [AchievementDefinition.tierCount] (0 = locked start).
  final int tierProgress;

  bool get isUnlocked => unlockedAt != null;

  int get clampedTierProgress {
    final max = definition.tierCount;
    if (tierProgress < 0) return 0;
    if (tierProgress > max) return max;
    return tierProgress;
  }
}

class AchievementsState {
  const AchievementsState({required this.items});

  final List<AchievementListItem> items;

  int get unlockedCount => items.where((item) => item.isUnlocked).length;
  int get totalCount => items.length;
}

/// UI-only for now: curated catalog + a few preview unlocks so locked/unlocked
/// Steam styling can be reviewed. Replace with AchievementsService later.
@injectable
class AchievementsBloc extends SafeBloc<AchievementsEvent, AchievementsState> {
  AchievementsBloc() : super(_previewState()) {
    on<_Started>(_onStarted);
  }

  void _onStarted(_Started event, Emitter<AchievementsState> emit) {
    emit(_previewState());
  }

  static AchievementsState _previewState() {
    final now = DateTime.now();
    final previewUnlocked = <AchievementId, DateTime>{
      AchievementId.apprenticeFirstSpark: now.subtract(const Duration(days: 12)),
      AchievementId.powersOfTen: now.subtract(const Duration(days: 9)),
      AchievementId.firstReaction: now.subtract(const Duration(days: 7)),
      AchievementId.boilingPoint: now.subtract(const Duration(days: 4)),
      AchievementId.sidebarTourist: now.subtract(const Duration(days: 1)),
    };
    final previewProgress = <AchievementId, int>{
      AchievementId.labHours: 1,
      AchievementId.sparkCollector: 2,
      AchievementId.basicTraining: 1,
      AchievementId.mergeAddict: 1,
      AchievementId.treeClimber: 1,
    };

    final items = AchievementsCatalog.all
        .map(
          (definition) => AchievementListItem(
            definition: definition,
            unlockedAt: previewUnlocked[definition.id],
            tierProgress: previewUnlocked.containsKey(definition.id)
                ? definition.tierCount
                : (previewProgress[definition.id] ?? 0),
          ),
        )
        .toList(growable: false);

    return AchievementsState(items: items);
  }
}
