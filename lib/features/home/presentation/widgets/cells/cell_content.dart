import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idle_laboratory/core/enums/cells_tab.dart';
import 'package:idle_laboratory/core/extensions/build_context_ext.dart';
import 'package:idle_laboratory/core/extensions/cells_tab_l10n_ext.dart';
import 'package:idle_laboratory/core/extensions/tutorial_segment_ext.dart';
import 'package:idle_laboratory/core/widgets/top_navigation_bar.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/cells/cells_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/navigation/navigation_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/prestige/prestige_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/story_lore/story_lore_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/controllers/tutorial_controller.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/cells/energy_cells_content.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/cells/overview_content.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/production/production_content.dart';

class CellContent extends StatefulWidget {
  const CellContent({super.key});

  @override
  State<CellContent> createState() => _CellContentState();
}

class _CellContentState extends State<CellContent> {
  CellsBloc? _cellsBloc;
  PrestigeBloc? _prestigeBloc;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final cellsBloc = context.read<CellsBloc>();
    if (!identical(_cellsBloc, cellsBloc)) {
      _cellsBloc?.add(const CellsEvent.setWatching(watching: false));
      _cellsBloc = cellsBloc;
      cellsBloc.add(const CellsEvent.setWatching(watching: true));
    }
    final prestigeBloc = context.read<PrestigeBloc>();
    if (!identical(_prestigeBloc, prestigeBloc)) {
      _prestigeBloc?.add(const PrestigeEvent.setWatching(watching: false));
      _prestigeBloc = prestigeBloc;
      prestigeBloc.add(const PrestigeEvent.setWatching(watching: true));
    }
  }

  @override
  void dispose() {
    _cellsBloc?.add(const CellsEvent.setWatching(watching: false));
    _prestigeBloc?.add(const PrestigeEvent.setWatching(watching: false));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocListener<NavigationBloc, NavigationState>(
    listenWhen: (prev, curr) => prev.cellsTab != curr.cellsTab,
    listener: (context, state) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        final segment = state.cellsTab.tutorialSegment;
        if (segment == null) return;
        final lore = context.read<StoryLoreBloc>();
        if (lore.state.hasSeenTutorialSegment(segment) || lore.state.pendingOnboardingPlay) return;
        TutorialController.showTabTutorial(
          context,
          cellsTab: state.cellsTab,
          onFinish: () => lore.add(StoryLoreEvent.tutorialSegmentCompleted(segment)),
        );
      });
    },
    child: BlocSelector<NavigationBloc, NavigationState, CellsTab>(
      selector: (state) => state.cellsTab,
      builder: (context, selectedTab) => Column(
        children: [
          TopNavigationBar<CellsTab>(
            sectionKey: TutorialController.topNavKey,
            tabs: CellsTab.values,
            selectedTab: selectedTab,
            onTabSelected: (tab) => context.read<NavigationBloc>().add(NavigationEvent.cellsTabChanged(tab)),
            tabLabel: (context, tab) => tab.localize(context.l10n),
          ),
          const SizedBox(height: 12),
          Expanded(child: _buildTabContent(selectedTab)),
        ],
      ),
    ),
  );

  Widget _buildTabContent(CellsTab tab) => switch (tab) {
    CellsTab.energyCells => const EnergyCellsContent(),
    CellsTab.production => const ProductionContent(),
    CellsTab.overview => const OverviewContent(),
  };
}
