import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idle_laboratory/core/bloc/app_layout/app_layout_bloc.dart';
import 'package:idle_laboratory/core/enums/app_version_enum.dart';
import 'package:idle_laboratory/core/enums/story_beat_id.dart';
import 'package:idle_laboratory/core/extensions/build_context_ext.dart';
import 'package:idle_laboratory/core/theme/theme_ext.dart';
import 'package:idle_laboratory/core/widgets/section_card.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/achievements/achievements_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/feedback/toast/feedback_toast_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/settings/settings_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/story_lore/story_lore_bloc.dart';

class SettingsToggle extends StatelessWidget {
  const SettingsToggle({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AppLayoutBloc, AppLayoutState, AppVersionEnum>(
      selector: (state) => state.appVersion,
      builder: (context, appVersion) {
        final isMobile = appVersion == AppVersionEnum.mobile;
        final padding = isMobile ? 12.0 : 16.0;

        return ListView(
          padding: EdgeInsets.all(padding),
          children: [
            SectionCard(
              padding: EdgeInsets.symmetric(horizontal: padding, vertical: isMobile ? 8 : 12),
              child: BlocSelector<SettingsBloc, SettingsState, bool>(
                selector: (state) => state.isScientificNotation,
                builder: (context, isScientific) => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(context.l10n.scientificNotation, style: context.styles.bodyLabel),
                    ),
                    InkWell(
                      onTap: () {
                        final enabling = !isScientific;
                        context.read<SettingsBloc>().add(const SettingsEvent.toggleScientificNotation());
                        if (enabling) {
                          context.read<AchievementsBloc>().add(const AchievementsEvent.scientificNotationEnabled());
                        }
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: isScientific ? context.color.primary : context.color.background,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isScientific ? context.l10n.on : context.l10n.off,
                          style: context.styles.buttonLabel,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (kDebugMode) ...[
              SizedBox(height: padding),
              SectionCard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _DebugStoryBeatTile(
                      label: context.l10n.debugStoryBeatDarkMatterUnlock,
                      beat: StoryBeatId.darkMatterUnlocked,
                    ),
                    const Divider(height: 1),
                    _DebugStoryBeatTile(
                      label: context.l10n.debugStoryBeatDarkMatterProductionMax,
                      beat: StoryBeatId.darkMatterProductionMaxed,
                    ),
                    const Divider(height: 1),
                    _DebugStoryBeatTile(
                      label: context.l10n.debugStoryBeatBloodDrop,
                      beat: StoryBeatId.firstBloodDrop,
                    ),
                    const Divider(height: 1),
                    _DebugStoryBeatTile(
                      label: context.l10n.debugStoryBeatAbyssalHeart,
                      beat: StoryBeatId.abyssalHeartCrafted,
                    ),
                    const Divider(height: 1),
                    const _DebugCraftBloodstoneTile(),
                    const Divider(height: 1),
                    const _DebugTriggerTestAchievementTile(),
                    const Divider(height: 1),
                    const _DebugTriggerFeedbackToastTile(),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _DebugStoryBeatTile extends StatelessWidget {
  const _DebugStoryBeatTile({required this.label, required this.beat});

  final String label;
  final StoryBeatId beat;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.read<StoryLoreBloc>().add(StoryLoreEvent.debugShow(beat)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Text(label, style: context.styles.bodyLabel),
        ),
      ),
    );
  }
}

class _DebugCraftBloodstoneTile extends StatelessWidget {
  const _DebugCraftBloodstoneTile();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.read<StoryLoreBloc>().add(const StoryLoreEvent.debugReplayEnding()),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Text(context.l10n.debugCraftBloodstone, style: context.styles.bodyLabel),
        ),
      ),
    );
  }
}

class _DebugTriggerTestAchievementTile extends StatelessWidget {
  const _DebugTriggerTestAchievementTile();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.read<AchievementsBloc>().add(const AchievementsEvent.debugTriggerTestAchievement()),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Text(context.l10n.debugTriggerTestAchievement, style: context.styles.bodyLabel),
        ),
      ),
    );
  }
}

class _DebugTriggerFeedbackToastTile extends StatelessWidget {
  const _DebugTriggerFeedbackToastTile();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.read<FeedbackToastBloc>().add(
          FeedbackToastEvent.enqueue(context.l10n.feedbackSendSuccess),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Text(context.l10n.debugTriggerFeedbackToast, style: context.styles.bodyLabel),
        ),
      ),
    );
  }
}
