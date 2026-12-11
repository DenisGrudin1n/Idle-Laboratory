import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idle_laboratory/core/bloc/app_layout/app_layout_bloc.dart';
import 'package:idle_laboratory/core/enums/app_version_enum.dart';
import 'package:idle_laboratory/core/extensions/build_context_ext.dart';
import 'package:idle_laboratory/core/widgets/app_scrollbar.dart';
import 'package:idle_laboratory/core/widgets/section_card.dart';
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
                        vertical: isMobile ? 10 : 12,
                      ),
                      child: BlocBuilder<SettingsBloc, SettingsState>(
                        buildWhen: (previous, current) =>
                            previous.musicVolume != current.musicVolume ||
                            previous.sfxVolume != current.sfxVolume ||
                            previous.voiceVolume != current.voiceVolume,
                        builder: (context, state) => Column(
                          children: [
                            SettingsVolumeSliderRow(
                              label: l10n.settingsMusicVolume,
                              value: state.musicVolume,
                              onChanged: (value) => context.read<SettingsBloc>().add(
                                    SettingsEvent.musicVolumeChanged(value),
                                  ),
                            ),
                            SizedBox(height: isMobile ? 8 : 10),
                            SettingsVolumeSliderRow(
                              label: l10n.settingsSfxVolume,
                              value: state.sfxVolume,
                              onChanged: (value) => context.read<SettingsBloc>().add(
                                    SettingsEvent.sfxVolumeChanged(value),
                                  ),
                            ),
                            SizedBox(height: isMobile ? 8 : 10),
                            SettingsVolumeSliderRow(
                              label: l10n.settingsVoiceVolume,
                              value: state.voiceVolume,
                              onChanged: (value) => context.read<SettingsBloc>().add(
                                    SettingsEvent.voiceVolumeChanged(value),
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
