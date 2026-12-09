import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:idle_laboratory/core/extensions/achievement_l10n_ext.dart';
import 'package:idle_laboratory/core/extensions/build_context_ext.dart';
import 'package:idle_laboratory/core/theme/theme_ext.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/achievements/achievements_bloc.dart';
import 'package:intl/intl.dart';

class AchievementTile extends StatelessWidget {
  const AchievementTile({
    required this.item,
    required this.isMobile,
    super.key,
  });

  final AchievementListItem item;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = context.color;
    final unlocked = item.isUnlocked;
    final opacity = unlocked ? 1.0 : 0.42;
    final iconSize = isMobile ? 36.0 : 48.0;
    final titleSize = isMobile ? 13.0 : 16.0;
    final bodySize = isMobile ? 11.0 : 13.0;
    final metaSize = isMobile ? 9.0 : 10.5;
    final percent = item.definition.estimatedGlobalUnlockPercent.toStringAsFixed(1);
    final unlockedLabel = item.unlockedAt == null
        ? null
        : l10n.achievementUnlockedOn(
            DateFormat('MMM d, y, h:mm a').format(item.unlockedAt!),
          );

    return Opacity(
      opacity: opacity,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: isMobile ? 8 : 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: iconSize + 12,
                  height: iconSize + 12,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: unlocked
                        ? color.primary.withValues(alpha: 0.18)
                        : color.background.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: unlocked
                          ? color.primary.withValues(alpha: 0.55)
                          : color.sectionBorder.withValues(alpha: 0.5),
                      width: 1.5,
                    ),
                  ),
                  child: HugeIcon(
                    icon: item.definition.icon,
                    size: iconSize * 0.62,
                    color: unlocked ? color.primary : color.primaryText.withValues(alpha: 0.7),
                    strokeWidth: 1.6,
                  ),
                ),
                SizedBox(width: isMobile ? 10 : 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.definition.id.title(l10n),
                        style: context.styles.sectionTitle.copyWith(
                          fontSize: titleSize,
                          color: unlocked ? color.titleText : color.primaryText,
                        ),
                      ),
                      SizedBox(height: isMobile ? 4 : 6),
                      Text(
                        item.definition.id.description(l10n),
                        style: context.styles.bodyLabel.copyWith(
                          fontSize: bodySize,
                          fontWeight: FontWeight.w400,
                          height: 1.35,
                          color: color.primaryText.withValues(alpha: unlocked ? 0.9 : 0.75),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: isMobile ? 8 : 10),
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                isMobile ? 12 : 14,
                isMobile ? 8 : 9,
                isMobile ? 12 : 14,
                isMobile ? 8 : 9,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: unlocked ? 0.16 : 0.12),
                    Colors.black.withValues(alpha: unlocked ? 0.26 : 0.2),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (unlockedLabel != null) ...[
                    Text(
                      unlockedLabel,
                      style: context.styles.compactAccentValue.copyWith(fontSize: metaSize),
                    ),
                    SizedBox(height: isMobile ? 2 : 3),
                  ],
                  Text(
                    l10n.achievementGlobalPercent(percent),
                    style: context.styles.compactValue.copyWith(
                      fontSize: metaSize,
                      color: color.primaryText.withValues(alpha: unlocked ? 0.55 : 0.45),
                    ),
                  ),
                ],
              ),
            ),
            if (!unlocked && item.definition.isProgressive && item.clampedTierProgress > 0) ...[
              SizedBox(height: isMobile ? 8 : 10),
              _ProgressRow(
                current: item.clampedTierProgress,
                target: item.definition.tierCount,
                isMobile: isMobile,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.current,
    required this.target,
    required this.isMobile,
  });

  final int current;
  final int target;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = context.color;
    final ratio = target == 0 ? 0.0 : current / target;

    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              minHeight: isMobile ? 6 : 8,
              backgroundColor: color.background.withValues(alpha: 0.7),
              color: color.primary.withValues(alpha: 0.75),
            ),
          ),
        ),
        SizedBox(width: isMobile ? 8 : 10),
        Text(
          l10n.achievementProgressLabel(current, target),
          style: context.styles.compactValue.copyWith(fontSize: isMobile ? 10 : 12),
        ),
      ],
    );
  }
}
