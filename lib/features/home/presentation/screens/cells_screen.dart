import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idle_laboratory/core/bloc/app_layout/app_layout_bloc.dart';
import 'package:idle_laboratory/core/enums/app_version_enum.dart';
import 'package:idle_laboratory/core/enums/main_navigation_tab.dart';
import 'package:idle_laboratory/core/helper/get_it_service_locator.dart';
import 'package:idle_laboratory/core/theme/theme_ext.dart';
import 'package:idle_laboratory/features/home/domain/ports/feedback_image_pick_port.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/achievements/achievements_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/feedback/feedback_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/navigation/navigation_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/story_lore/story_lore_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/support/support_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/controllers/story_lore_controller.dart';
import 'package:idle_laboratory/features/home/presentation/controllers/tutorial_controller.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/achievements/achievements_content.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/cells/cell_content.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/crafting/crafting_content.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/feedback/feedback_content.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/main_navigation_bar.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/settings/settings_content.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/statistics/statistics_content.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/support/support_content.dart';

class CellsScreen extends StatefulWidget {
  const CellsScreen({super.key});

  @override
  State<CellsScreen> createState() => _CellsScreenState();
}

class _CellsScreenState extends State<CellsScreen> {
  var _onboardingInFlight = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final tab = context.read<NavigationBloc>().state.mainTab;
      context.read<AchievementsBloc>().add(AchievementsEvent.mainTabVisited(tab));
      _playPendingOnboarding();
    });
  }

  Future<void> _playPendingOnboarding() async {
    if (!mounted || _onboardingInFlight) return;
    final lore = context.read<StoryLoreBloc>();
    if (!lore.state.pendingOnboardingPlay) return;

    _onboardingInFlight = true;
    try {
      await StoryLoreController.playPrologueThenTutorial(context);
    } finally {
      _onboardingInFlight = false;
    }
  }

  Widget _buildContent(MainNavigationTab selectedTab) => switch (selectedTab) {
    MainNavigationTab.cells => const CellContent(),
    MainNavigationTab.crafting => const CraftingContent(),
    MainNavigationTab.settings => const SettingsContent(),
    MainNavigationTab.statistics => const StatisticsContent(),
    MainNavigationTab.achievements => const AchievementsContent(),
    MainNavigationTab.feedback => BlocProvider(
      create: (_) => getIt<FeedbackBloc>(),
      child: FeedbackContent(imagePicker: getIt<FeedbackImagePickPort>()),
    ),
    MainNavigationTab.support => BlocProvider(create: (_) => getIt<SupportBloc>(), child: const SupportContent()),
  };

  void _maybeShowTabTutorial({required BuildContext context, required NavigationState state}) {
    if (state.mainTab == MainNavigationTab.cells) {
      TutorialController.maybeShowTabTutorial(context, cellsTab: state.cellsTab);
    } else if (state.mainTab == MainNavigationTab.crafting) {
      TutorialController.maybeShowTabTutorial(context, craftingTab: state.craftingTab);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    return MultiBlocListener(
      listeners: [
        BlocListener<StoryLoreBloc, StoryLoreState>(
          listenWhen: (prev, curr) => curr.pendingOnboardingPlay && !prev.pendingOnboardingPlay,
          listener: (context, state) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _playPendingOnboarding();
            });
          },
        ),
        BlocListener<StoryLoreBloc, StoryLoreState>(
          listenWhen: (prev, curr) => curr.pendingBeat != null && prev.pendingBeat != curr.pendingBeat,
          listener: (context, state) {
            final beat = state.pendingBeat!;
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              if (!context.mounted) return;
              await StoryLoreController.playBeat(context, beat);
              if (!context.mounted) return;
              context.read<StoryLoreBloc>().add(const StoryLoreEvent.beatDismissed());
            });
          },
        ),
        BlocListener<StoryLoreBloc, StoryLoreState>(
          listenWhen: (prev, curr) => curr.pendingEndingPlay && !prev.pendingEndingPlay,
          listener: (context, state) {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              if (!context.mounted) return;
              await StoryLoreController.playEndingSequence(context);
              if (!context.mounted) return;
              context.read<StoryLoreBloc>().add(const StoryLoreEvent.endingSequenceCompleted());
              context.read<AchievementsBloc>().add(const AchievementsEvent.endingSequenceCompleted());
            });
          },
        ),
        BlocListener<NavigationBloc, NavigationState>(
          listenWhen: (prev, curr) => prev.mainTab != curr.mainTab,
          listener: (context, state) {
            context.read<AchievementsBloc>().add(AchievementsEvent.mainTabVisited(state.mainTab));
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!context.mounted) return;
              _maybeShowTabTutorial(context: context, state: state);
            });
          },
        ),
      ],
      child: BlocSelector<NavigationBloc, NavigationState, MainNavigationTab>(
        selector: (state) => state.mainTab,
        builder: (context, selectedTab) => Scaffold(
          backgroundColor: color.background,
          body: SafeArea(
            child: BlocSelector<AppLayoutBloc, AppLayoutState, AppVersionEnum>(
              selector: (state) => state.appVersion,
              builder: (context, appVersion) {
                final isMobile = appVersion == AppVersionEnum.mobile;
                final mainNavigationBarPadding = isMobile
                    ? const EdgeInsets.only(top: 12)
                    : const EdgeInsets.only(top: 24, left: 24, bottom: 24);
                final contentPadding = isMobile
                    ? const EdgeInsets.only(top: 12)
                    : const EdgeInsets.only(top: 24, right: 24, bottom: 24);
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RepaintBoundary(
                      child: Padding(
                        padding: mainNavigationBarPadding,
                        child: MainNavigationBar(
                          selectedTab: selectedTab,
                          onTabSelected: (tab) =>
                              context.read<NavigationBloc>().add(NavigationEvent.mainTabChanged(tab)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: RepaintBoundary(
                        child: Padding(padding: contentPadding, child: _buildContent(selectedTab)),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
