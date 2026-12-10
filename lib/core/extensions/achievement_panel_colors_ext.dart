import 'package:flutter/material.dart';
import 'package:idle_laboratory/core/theme/app_color.dart';

/// Shared dark meta-panel fills (Achievements list unlocked strip + toast card).
extension AchievementPanelColorsExt on AppColor {
  /// Unlocked meta top stop (`AchievementTile` / toast).
  Color get unlockedMetaTop => Color.alphaBlend(const Color(0x29000000), drawerBackground);

  /// Unlocked meta bottom stop (`AchievementTile` / toast).
  Color get unlockedMetaBottom => Color.alphaBlend(const Color(0x42000000), drawerBackground);

  /// Locked meta top stop.
  Color get lockedMetaTop => Color.alphaBlend(const Color(0x1F000000), drawerBackground);

  /// Locked meta bottom stop.
  Color get lockedMetaBottom => Color.alphaBlend(const Color(0x33000000), drawerBackground);
}
