import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idle_laboratory/core/bloc/app_layout/app_layout_bloc.dart';
import 'package:idle_laboratory/core/enums/app_version_enum.dart';
import 'package:idle_laboratory/core/enums/cells_tab.dart';
import 'package:idle_laboratory/core/enums/magician_emotion.dart';
import 'package:idle_laboratory/core/enums/main_navigation_tab.dart';
import 'package:idle_laboratory/core/extensions/build_context_ext.dart';
import 'package:idle_laboratory/core/theme/theme_ext.dart';
import 'package:idle_laboratory/core/widgets/action_button.dart';
import 'package:idle_laboratory/core/widgets/app_scrollbar.dart';
import 'package:idle_laboratory/core/widgets/magician_sprite.dart';
import 'package:idle_laboratory/core/widgets/section_card.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/navigation/navigation_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/story_lore/story_lore_bloc.dart';

class OverviewContent extends StatefulWidget {
  const OverviewContent({super.key});

  @override
  State<OverviewContent> createState() => _OverviewContentState();
}

class _OverviewContentState extends State<OverviewContent> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _replayTutorial(BuildContext context) {
    context.read<NavigationBloc>()
      ..add(const NavigationEvent.mainTabChanged(MainNavigationTab.cells))
      ..add(const NavigationEvent.cellsTabChanged(CellsTab.energyCells));
    context.read<StoryLoreBloc>().add(const StoryLoreEvent.replayOnboarding());
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AppLayoutBloc, AppLayoutState, AppVersionEnum>(
      selector: (state) => state.appVersion,
      builder: (context, appVersion) {
        final isMobile = appVersion == AppVersionEnum.mobile;
        final isDesk = appVersion == AppVersionEnum.desk;
        final padding = isMobile ? 12.0 : 20.0;
        final gap = SizedBox(height: isMobile ? 16 : 24);
        final spriteSize = isDesk ? 260.0 : (isMobile ? 160.0 : 220.0);
        final l10n = context.l10n;

        return AppScrollbar(
          controller: _scrollController,
          child: ListView(
            controller: _scrollController,
            padding: EdgeInsets.zero,
            children: [
              SectionCard(
                padding: EdgeInsets.all(padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.overviewLoreTitle, style: context.styles.sectionHeaderTitle),
                    SizedBox(height: isMobile ? 12 : 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        MagicianSprite(emotion: MagicianEmotion.kind, size: spriteSize),
                        SizedBox(width: isMobile ? 12 : 16),
                        Expanded(
                          child: Text(
                            l10n.overviewLoreBody,
                            style: context.styles.bodyLabel.copyWith(
                              fontWeight: FontWeight.w400,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: isMobile ? 16 : 20),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(isMobile ? 12 : 14),
                      decoration: BoxDecoration(
                        color: context.color.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: context.color.primary.withValues(alpha: 0.45)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.overviewQuestTitle,
                            style: context.styles.sectionHeaderTitle.copyWith(
                              color: context.color.primary,
                              fontSize: isMobile ? 14 : 16,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.overviewQuestDesc,
                            style: context.styles.compactValue.copyWith(height: 1.35),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              gap,
              SectionCard(
                padding: EdgeInsets.all(padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.overviewTutorialTitle, style: context.styles.sectionHeaderTitle),
                    SizedBox(height: isMobile ? 8 : 10),
                    Text(
                      l10n.overviewTutorialDesc,
                      style: context.styles.bodyLabel.copyWith(
                        fontWeight: FontWeight.w400,
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: isMobile ? 14 : 18),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: ActionButton(
                        icon: Icons.school_outlined,
                        label: l10n.overviewReplayTutorial,
                        iconSize: isMobile ? 16 : 18,
                        fontSize: isMobile ? 12 : 14,
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 14 : 18,
                          vertical: isMobile ? 10 : 12,
                        ),
                        onTap: () => _replayTutorial(context),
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
