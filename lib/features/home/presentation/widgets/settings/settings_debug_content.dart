import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idle_laboratory/core/bloc/app_layout/app_layout_bloc.dart';
import 'package:idle_laboratory/core/enums/app_version_enum.dart';
import 'package:idle_laboratory/core/enums/story_beat_id.dart';
import 'package:idle_laboratory/core/extensions/build_context_ext.dart';
import 'package:idle_laboratory/core/theme/theme_ext.dart';
import 'package:idle_laboratory/core/widgets/app_scrollbar.dart';
import 'package:idle_laboratory/core/widgets/section_card.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/achievements/achievements_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/feedback/toast/feedback_toast_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/story_lore/story_lore_bloc.dart';

class SettingsDebugContent extends StatefulWidget {
  const SettingsDebugContent({super.key});

  @override
  State<SettingsDebugContent> createState() => _SettingsDebugContentState();
}

class _SettingsDebugContentState extends State<SettingsDebugContent> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AppLayoutBloc, AppLayoutState, AppVersionEnum>(
      selector: (state) => state.appVersion,
      builder: (context, appVersion) {
        final isMobile = appVersion == AppVersionEnum.mobile;
        final padding = isMobile ? 12.0 : 16.0;
        final l10n = context.l10n;

        return AppScrollbar(
          controller: _scrollController,
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverPadding(
                padding: EdgeInsets.all(padding),
                sliver: SliverList.list(
                  children: [
                    SectionCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _DebugStoryBeatTile(
                            label: l10n.debugStoryBeatDarkMatterUnlock,
                            beat: StoryBeatId.darkMatterUnlocked,
                          ),
                          const Divider(height: 1),
                          _DebugStoryBeatTile(
                            label: l10n.debugStoryBeatDarkMatterProductionMax,
                            beat: StoryBeatId.darkMatterProductionMaxed,
                          ),
                          const Divider(height: 1),
                          _DebugStoryBeatTile(
                            label: l10n.debugStoryBeatBloodDrop,
                            beat: StoryBeatId.firstBloodDrop,
                          ),
                          const Divider(height: 1),
                          _DebugStoryBeatTile(
                            label: l10n.debugStoryBeatAbyssalHeart,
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
                ),
              ),
            ],
          ),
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
        onTap: () =>
            context.read<AchievementsBloc>().add(const AchievementsEvent.debugTriggerTestAchievement()),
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
