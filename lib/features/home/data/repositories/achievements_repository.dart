import 'package:idle_laboratory/features/home/domain/models/achievements_progress_model/achievements_progress_model.dart';

abstract class AchievementsRepository {
  Future<AchievementsProgressModel?> getProgress();
  Future<void> saveProgress(AchievementsProgressModel progress);
  Future<void> clearAll();
}
