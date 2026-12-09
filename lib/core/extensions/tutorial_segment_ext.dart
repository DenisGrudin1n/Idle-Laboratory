import 'package:idle_laboratory/core/enums/cells_tab.dart';
import 'package:idle_laboratory/core/enums/crafting_tab.dart';
import 'package:idle_laboratory/core/enums/tutorial_segment_id.dart';

extension CellsTabTutorialSegmentExt on CellsTab {
  TutorialSegmentId? get tutorialSegment => switch (this) {
    CellsTab.production => TutorialSegmentId.production,
    CellsTab.energyCells || CellsTab.overview => null,
  };
}

extension CraftingTabTutorialSegmentExt on CraftingTab {
  TutorialSegmentId? get tutorialSegment => switch (this) {
    CraftingTab.crafting => TutorialSegmentId.crafting,
    CraftingTab.storage => TutorialSegmentId.storage,
    CraftingTab.research => TutorialSegmentId.research,
    CraftingTab.overview => null,
  };
}
