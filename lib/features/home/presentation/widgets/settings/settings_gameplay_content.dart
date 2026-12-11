import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idle_laboratory/core/bloc/app_layout/app_layout_bloc.dart';
import 'package:idle_laboratory/core/enums/app_version_enum.dart';
import 'package:idle_laboratory/core/extensions/build_context_ext.dart';
import 'package:idle_laboratory/core/widgets/app_scrollbar.dart';
import 'package:idle_laboratory/core/widgets/section_card.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/achievements/achievements_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/settings/settings_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/settings/settings_shared_rows.dart';

class SettingsGameplayContent extends StatefulWidget {
  const SettingsGameplayContent({super.key});

  @override
  State<SettingsGameplayContent> createState() => _SettingsGameplayContentState();
}

class _SettingsGameplayContentState extends State<SettingsGameplayContent> {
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
                      padding: EdgeInsets.symmetric(
                        horizontal: padding,
                        vertical: isMobile ? 8 : 12,
                      ),
                      child: BlocSelector<SettingsBloc, SettingsState, bool>(
                        selector: (state) => state.isScientificNotation,
                        builder: (context, isScientific) => SettingsToggleRow(
                          label: l10n.scientificNotation,
                          value: isScientific,
                          onTap: () {
                            final enabling = !isScientific;
                            context.read<SettingsBloc>().add(
                                  const SettingsEvent.toggleScientificNotation(),
                                );
                            if (enabling) {
                              context.read<AchievementsBloc>().add(
                                    const AchievementsEvent.scientificNotationEnabled(),
                                  );
                            }
                          },
                        ),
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
