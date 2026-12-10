import 'package:idle_laboratory/core/enums/story_beat_id.dart';
import 'package:idle_laboratory/core/enums/tutorial_segment_id.dart';

/// Reads are synchronous: story state is built eagerly from already-loaded prefs.
abstract class StoryLoreRepository {
  bool isBeatSeen(StoryBeatId beat);
  bool isEndingSeen();
  bool isTutorialSegmentSeen(TutorialSegmentId segment);
  Future<void> saveBeatSeen(StoryBeatId beat);
  Future<void> saveEndingSeen();
  Future<void> saveTutorialSegmentSeen(TutorialSegmentId segment);
  Future<void> clearBeat(StoryBeatId beat);
  Future<void> clearEndingSeen();
  Future<void> clearTutorialSegment(TutorialSegmentId segment);
  Future<void> clearAllTutorialSegments();
}
