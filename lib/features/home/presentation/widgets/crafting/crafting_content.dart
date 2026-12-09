import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idle_laboratory/core/enums/crafting_tab.dart';
import 'package:idle_laboratory/core/extensions/build_context_ext.dart';
import 'package:idle_laboratory/core/extensions/crafting_tab_l10n_ext.dart';
import 'package:idle_laboratory/core/extensions/tutorial_segment_ext.dart';
import 'package:idle_laboratory/core/theme/theme_ext.dart';
import 'package:idle_laboratory/core/widgets/section_card.dart';
import 'package:idle_laboratory/core/widgets/top_navigation_bar.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/navigation/navigation_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/story_lore/story_lore_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/controllers/tutorial_controller.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/crafting/crafting_interface_panel.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/research/research_tree_view.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/storage/storage_badge.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/storage/storage_content.dart';

class CraftingContent extends StatelessWidget {
  const CraftingContent({super.key});

  @override
  Widget build(BuildContext context) => BlocListener<NavigationBloc, NavigationState>(
    listenWhen: (prev, curr) => prev.craftingTab != curr.craftingTab,
    listener: (context, state) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        final segment = state.craftingTab.tutorialSegment;
        if (segment == null) return;
        final lore = context.read<StoryLoreBloc>();
        if (lore.state.hasSeenTutorialSegment(segment) || lore.state.pendingOnboardingPlay) return;
        TutorialController.showTabTutorial(
          context,
          craftingTab: state.craftingTab,
          onFinish: () => lore.add(StoryLoreEvent.tutorialSegmentCompleted(segment)),
        );
      });
    },
    child: BlocSelector<NavigationBloc, NavigationState, CraftingTab>(
      selector: (state) => state.craftingTab,
      builder: (context, selectedTab) => Column(
        children: [
          TopNavigationBar<CraftingTab>(
            sectionKey: TutorialController.topNavKey,
            tabs: CraftingTab.values,
            selectedTab: selectedTab,
            onTabSelected: (tab) => context.read<NavigationBloc>().add(NavigationEvent.craftingTabChanged(tab)),
            tabLabel: (context, tab) => tab.localize(context.l10n),
            badgeBuilder: (context, tab) => tab == CraftingTab.storage ? const StorageBadge() : null,
          ),
          const SizedBox(height: 12),
          Expanded(child: _buildTabContent(context, selectedTab)),
        ],
      ),
    ),
  );

  Widget _buildTabContent(BuildContext context, CraftingTab tab) {
    final l10n = context.l10n;
    return switch (tab) {
      CraftingTab.crafting => SectionCard(
        key: TutorialController.craftingContainerKey,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.craftingInterfaceTitle, style: context.styles.sectionHeaderTitle),
              const SizedBox(height: 4),
              Text(l10n.craftingInterfaceOverview, style: context.styles.compactValue),
              const SizedBox(height: 16),
              const Expanded(child: CraftingInterfacePanel()),
            ],
          ),
        ),
      ),
      CraftingTab.storage => const StorageContent(),
      CraftingTab.research => const SectionCard(
        child: Padding(padding: EdgeInsets.all(12), child: ResearchTreeView()),
      ),
      CraftingTab.overview => Center(child: Text(context.l10n.comingSoon)),
    };
  }
}
