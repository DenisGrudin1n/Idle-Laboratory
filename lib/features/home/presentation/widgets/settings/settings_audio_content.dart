import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idle_laboratory/core/bloc/app_layout/app_layout_bloc.dart';
import 'package:idle_laboratory/core/enums/app_version_enum.dart';
import 'package:idle_laboratory/core/enums/main_music_theme.dart';
import 'package:idle_laboratory/core/extensions/build_context_ext.dart';
import 'package:idle_laboratory/core/extensions/main_music_theme_l10n_ext.dart';
import 'package:idle_laboratory/core/theme/theme_ext.dart';
import 'package:idle_laboratory/core/widgets/app_scrollbar.dart';
import 'package:idle_laboratory/core/widgets/section_card.dart';
import 'package:idle_laboratory/core/widgets/top_navigation_bar.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/settings/settings_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/settings/settings_shared_rows.dart';

class SettingsAudioContent extends StatefulWidget {
  const SettingsAudioContent({super.key});

  @override
  State<SettingsAudioContent> createState() => _SettingsAudioContentState();
}

class _SettingsAudioContentState extends State<SettingsAudioContent> {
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
        final gap = isMobile ? 10.0 : 12.0;
        final titleGap = isMobile ? 6.0 : 8.0;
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
                    Text(l10n.settingsMusicThemeTitle, style: context.styles.sectionHeaderTitle),
                    SizedBox(height: titleGap),
                    BlocSelector<SettingsBloc, SettingsState, MainMusicTheme>(
                      selector: (state) => state.mainMusicTheme,
                      builder: (context, theme) => TopNavigationBar<MainMusicTheme>(
                        tabs: MainMusicTheme.values,
                        selectedTab: theme,
                        onTabSelected: (selected) => context.read<SettingsBloc>().add(
                              SettingsEvent.mainMusicThemeChanged(selected),
                            ),
                        tabLabel: (context, tab) => tab.localize(l10n),
                      ),
                    ),
                    SizedBox(height: gap + 4),
                    Text(l10n.settingsVolumesTitle, style: context.styles.sectionHeaderTitle),
                    SizedBox(height: titleGap),
                    SectionCard(
                      padding: EdgeInsets.symmetric(
                        horizontal: padding,
                        vertical: isMobile ? 10 : 12,
                      ),
                      child: BlocBuilder<SettingsBloc, SettingsState>(
                        buildWhen: (previous, current) =>
                            previous.musicVolume != current.musicVolume ||
                            previous.sfxVolume != current.sfxVolume ||
                            previous.voiceVolume != current.voiceVolume ||
                            previous.musicEnabled != current.musicEnabled ||
                            previous.sfxEnabled != current.sfxEnabled ||
                            previous.voiceEnabled != current.voiceEnabled,
                        builder: (context, state) => Column(
                          children: [
                            SettingsVolumeSliderRow(
                              label: l10n.settingsMusicVolume,
                              value: state.musicVolume,
                              enabled: state.musicEnabled,
                              onChanged: (value) => context.read<SettingsBloc>().add(
                                    SettingsEvent.musicVolumeChanged(value),
                                  ),
                              onEnabledChanged: (enabled) => context.read<SettingsBloc>().add(
                                    SettingsEvent.musicEnabledChanged(enabled: enabled),
                                  ),
                            ),
                            SizedBox(height: isMobile ? 8 : 10),
                            SettingsVolumeSliderRow(
                              label: l10n.settingsSfxVolume,
                              value: state.sfxVolume,
                              enabled: state.sfxEnabled,
                              onChanged: (value) => context.read<SettingsBloc>().add(
                                    SettingsEvent.sfxVolumeChanged(value),
                                  ),
                              onEnabledChanged: (enabled) => context.read<SettingsBloc>().add(
                                    SettingsEvent.sfxEnabledChanged(enabled: enabled),
                                  ),
                            ),
                            SizedBox(height: isMobile ? 8 : 10),
                            SettingsVolumeSliderRow(
                              label: l10n.settingsVoiceVolume,
                              value: state.voiceVolume,
                              enabled: state.voiceEnabled,
                              onChanged: (value) => context.read<SettingsBloc>().add(
                                    SettingsEvent.voiceVolumeChanged(value),
                                  ),
                              onEnabledChanged: (enabled) => context.read<SettingsBloc>().add(
                                    SettingsEvent.voiceEnabledChanged(enabled: enabled),
                                  ),
                            ),
                          ],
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
