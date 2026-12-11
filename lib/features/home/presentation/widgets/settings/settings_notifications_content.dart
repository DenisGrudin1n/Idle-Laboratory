import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idle_laboratory/core/bloc/app_layout/app_layout_bloc.dart';
import 'package:idle_laboratory/core/enums/app_version_enum.dart';
import 'package:idle_laboratory/core/extensions/build_context_ext.dart';
import 'package:idle_laboratory/core/widgets/app_scrollbar.dart';
import 'package:idle_laboratory/core/widgets/section_card.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/settings/settings_shared_rows.dart';

class SettingsNotificationsContent extends StatefulWidget {
  const SettingsNotificationsContent({super.key});

  @override
  State<SettingsNotificationsContent> createState() => _SettingsNotificationsContentState();
}

class _SettingsNotificationsContentState extends State<SettingsNotificationsContent> {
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
                          SettingsPlaceholderTile(label: l10n.settingsNotificationOfflineReady),
                          const Divider(height: 1),
                          SettingsPlaceholderTile(label: l10n.settingsNotificationCraftFinished),
                          const Divider(height: 1),
                          SettingsPlaceholderTile(label: l10n.settingsNotificationPrestigeAvailable),
                          const Divider(height: 1),
                          SettingsPlaceholderTile(label: l10n.settingsNotificationStoryBeat),
                          const Divider(height: 1),
                          SettingsPlaceholderTile(label: l10n.settingsNotificationIdleReminder),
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
