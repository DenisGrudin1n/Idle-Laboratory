import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idle_laboratory/core/bloc/app_layout/app_layout_bloc.dart';
import 'package:idle_laboratory/core/enums/app_version_enum.dart';
import 'package:idle_laboratory/core/extensions/achievement_l10n_ext.dart';
import 'package:idle_laboratory/core/extensions/achievement_presentation_ext.dart';
import 'package:idle_laboratory/core/extensions/build_context_ext.dart';
import 'package:idle_laboratory/core/theme/theme_ext.dart';
import 'package:idle_laboratory/core/widgets/app_divider.dart';
import 'package:idle_laboratory/core/widgets/app_scrollbar.dart';
import 'package:idle_laboratory/core/widgets/section_card.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/achievements/achievements_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/achievements/achievement_tile.dart';
import 'package:idle_laboratory/l10n/app_localizations.dart';

class AchievementsContent extends StatefulWidget {
  const AchievementsContent({super.key});

  @override
  State<AchievementsContent> createState() => _AchievementsContentState();
}

class _AchievementsContentState extends State<AchievementsContent> {
  final _scrollController = ScrollController();
  AchievementsBloc? _achievementsBloc;
  var _watching = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bloc = context.read<AchievementsBloc>();
    if (_watching && identical(_achievementsBloc, bloc)) return;
    _achievementsBloc?.add(const AchievementsEvent.setWatching(watching: false));
    _achievementsBloc = bloc;
    _watching = true;
    bloc.add(const AchievementsEvent.setWatching(watching: true));
  }

  @override
  void dispose() {
    _achievementsBloc?.add(const AchievementsEvent.setWatching(watching: false));
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AppLayoutBloc, AppLayoutState, AppVersionEnum>(
      selector: (state) => state.appVersion,
      builder: (context, appVersion) {
        final isMobile = appVersion == AppVersionEnum.mobile;
        final padding = isMobile ? 12.0 : 20.0;

        return SectionCard(
          padding: EdgeInsets.all(padding),
          child: BlocSelector<AchievementsBloc, AchievementsState, List<AchievementListItem>>(
            selector: (state) => state.items,
            builder: (context, rawItems) {
              final l10n = context.l10n;
              final items = _sortedByRarityThenTitle(rawItems, l10n);
              final unlockedCount = items.where((item) => item.isUnlocked).length;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.achievements, style: context.styles.sectionHeaderTitle),
                  SizedBox(height: isMobile ? 4 : 6),
                  Text(
                    l10n.achievementsUnlockedCount(unlockedCount, items.length),
                    style: context.styles.bodyLabel.copyWith(
                      fontWeight: FontWeight.w400,
                      color: context.color.primaryText.withValues(alpha: 0.8),
                    ),
                  ),
                  SizedBox(height: isMobile ? 10 : 14),
                  const AppDivider(),
                  SizedBox(height: isMobile ? 4 : 6),
                  Expanded(
                    child: AppScrollbar(
                      controller: _scrollController,
                      child: ListView.separated(
                        controller: _scrollController,
                        itemCount: items.length,
                        separatorBuilder: (_, _) => AppDivider(height: isMobile ? 12 : 16),
                        itemBuilder: (context, index) {
                          return AchievementTile(item: items[index], isMobile: isMobile);
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  /// Highest global unlock % first; equal % → A–Z by localized title.
  List<AchievementListItem> _sortedByRarityThenTitle(List<AchievementListItem> source, AppLocalizations l10n) {
    final items = List<AchievementListItem>.of(source)
      ..sort((a, b) {
        final byPercent = b.definition.id.estimatedGlobalUnlockPercent.compareTo(
          a.definition.id.estimatedGlobalUnlockPercent,
        );
        if (byPercent != 0) return byPercent;
        return a.definition.id.title(l10n).toLowerCase().compareTo(b.definition.id.title(l10n).toLowerCase());
      });
    return items;
  }
}
