import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:idle_laboratory/core/constants/achievements_catalog.dart';
import 'package:idle_laboratory/core/extensions/achievement_l10n_ext.dart';
import 'package:idle_laboratory/core/extensions/achievement_panel_colors_ext.dart';
import 'package:idle_laboratory/core/extensions/build_context_ext.dart';
import 'package:idle_laboratory/core/theme/theme_ext.dart';
import 'package:idle_laboratory/features/home/domain/models/achievement_toast_event.dart';

/// Steam-style achievement toast card (icon + header + title + description).
class AchievementToastCard extends StatelessWidget {
  const AchievementToastCard({
    required this.event,
    required this.isMobile,
    super.key,
  });

  final AchievementToastEvent event;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = context.color;
    final definition = AchievementsCatalog.byId(event.id);
    final isUnlock = event.kind == AchievementToastKind.unlocked;
    final header = isUnlock ? l10n.achievementToastUnlocked : l10n.achievementToastProgress;
    final iconBox = isMobile ? 40.0 : 60.0;
    final maxWidth = isMobile ? 252.0 : 380.0;
    final radius = isMobile ? 9.0 : 12.0;
    final pad = isMobile ? 9.0 : 14.0;
    final gap = isMobile ? 8.0 : 12.0;
    final titleSize = isMobile ? 12.0 : 16.0;
    final bodySize = isMobile ? 10.0 : 12.5;
    final headerSize = isMobile ? 9.0 : 11.0;
    final metaSize = isMobile ? 9.0 : 11.0;
    final barHeight = isMobile ? 5.0 : 7.0;

    final panelTop = color.unlockedMetaTop;
    final panelBottom = color.unlockedMetaBottom;
    final rim = isUnlock ? color.green.withValues(alpha: 0.45) : color.primary.withValues(alpha: 0.4);

    return Material(
      color: color.background.withValues(alpha: 0),
      borderRadius: BorderRadius.circular(radius),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            boxShadow: [
              BoxShadow(
                color: color.sectionBorder.withValues(alpha: 0.95),
                blurRadius: isMobile ? 18 : 24,
                offset: Offset(0, isMobile ? 8 : 10),
              ),
              BoxShadow(
                color: (isUnlock ? color.green : color.primary).withValues(alpha: 0.14),
                blurRadius: isMobile ? 14 : 18,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  border: Border.all(color: rim, width: 1.4),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [panelTop, panelBottom],
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.all(pad),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: iconBox,
                            height: iconBox,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: color.primary.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(isMobile ? 8 : 10),
                              border: Border.all(color: color.primary.withValues(alpha: 0.45)),
                            ),
                            child: HugeIcon(
                              icon: definition.icon,
                              size: iconBox * 0.55,
                              color: color.primary,
                              strokeWidth: 1.7,
                            ),
                          ),
                          SizedBox(width: gap),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  header,
                                  style: context.styles.compactValue.copyWith(
                                    fontSize: headerSize,
                                    color: isUnlock ? color.green : color.primaryText.withValues(alpha: 0.55),
                                    letterSpacing: 0.2,
                                  ),
                                ),
                                SizedBox(height: isMobile ? 2 : 4),
                                Text(
                                  event.id.title(l10n),
                                  style: context.styles.sectionTitle.copyWith(
                                    fontSize: titleSize,
                                    color: color.titleText,
                                  ),
                                ),
                                SizedBox(height: isMobile ? 2 : 4),
                                Text(
                                  event.id.description(l10n),
                                  style: context.styles.bodyLabel.copyWith(
                                    fontSize: bodySize,
                                    fontWeight: FontWeight.w400,
                                    height: 1.3,
                                    color: color.primaryText.withValues(alpha: 0.8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (event.showProgressBar) ...[
                        SizedBox(height: isMobile ? 8 : 12),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: (event.tierProgress / event.tierCount).clamp(0.0, 1.0),
                                  minHeight: barHeight,
                                  backgroundColor: color.background.withValues(alpha: 0.55),
                                  color: color.primary.withValues(alpha: 0.85),
                                ),
                              ),
                            ),
                            SizedBox(width: isMobile ? 6 : 10),
                            Text(
                              l10n.achievementProgressLabel(event.tierProgress, event.tierCount),
                              style: context.styles.compactValue.copyWith(fontSize: metaSize),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
