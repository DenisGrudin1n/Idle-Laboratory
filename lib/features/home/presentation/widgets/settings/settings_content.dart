import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:idle_laboratory/core/bloc/app_layout/app_layout_bloc.dart';
import 'package:idle_laboratory/core/enums/app_version_enum.dart';
import 'package:idle_laboratory/core/enums/settings_tab.dart';
import 'package:idle_laboratory/core/extensions/build_context_ext.dart';
import 'package:idle_laboratory/core/extensions/settings_tab_l10n_ext.dart';
import 'package:idle_laboratory/core/theme/theme_ext.dart';
import 'package:idle_laboratory/core/widgets/action_button.dart';
import 'package:idle_laboratory/core/widgets/app_dialog.dart';
import 'package:idle_laboratory/core/widgets/app_scrollbar.dart';
import 'package:idle_laboratory/core/widgets/section_card.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/navigation/navigation_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/settings/settings_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/settings/settings_audio_content.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/settings/settings_debug_content.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/settings/settings_gameplay_content.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/settings/settings_notifications_content.dart';

/// Settings hub: vertical section buttons → drill-down sub-screens (no top/side tabs).
class SettingsContent extends StatelessWidget {
  const SettingsContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<NavigationBloc, NavigationState, SettingsTab?>(
      selector: (state) => state.settingsSection,
      builder: (context, section) {
        if (section == null) return const _SettingsHub();
        return _SettingsSectionScreen(section: section);
      },
    );
  }
}

class _SettingsHub extends StatefulWidget {
  const _SettingsHub();

  @override
  State<_SettingsHub> createState() => _SettingsHubState();
}

class _SettingsHubState extends State<_SettingsHub> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _confirmExit(BuildContext context) async {
    final l10n = context.l10n;
    final confirm = await AppDialog.show<bool>(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.settingsExitTitle, style: context.styles.sectionHeaderTitle),
          const SizedBox(height: 8),
          Text(l10n.settingsExitConfirm, style: context.styles.sectionHeaderDescription),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: ActionButton(
                  icon: Icons.close_rounded,
                  label: l10n.cancel,
                  iconSize: 16,
                  fontSize: 12,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  borderWidth: 1.2,
                  enabledColor: context.color.drawerBackground.withValues(alpha: 0.72),
                  enabledTextColor: context.color.titleText,
                  borderColor: context.color.primary.withValues(alpha: 0.45),
                  onTap: () => Navigator.of(context).pop(false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ActionButton(
                  icon: Icons.logout_rounded,
                  label: l10n.settingsExitConfirmAction,
                  iconSize: 16,
                  fontSize: 12,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  borderWidth: 1.2,
                  enabledColor: const Color(0xFFB24747),
                  enabledTextColor: Colors.white,
                  borderColor: const Color(0xFFD66868),
                  onTap: () => Navigator.of(context).pop(true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if ((confirm ?? false) && context.mounted) {
      context.read<SettingsBloc>().add(const SettingsEvent.exitConfirmed());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AppLayoutBloc, AppLayoutState, AppVersionEnum>(
      selector: (state) => state.appVersion,
      builder: (context, appVersion) {
        final isMobile = appVersion == AppVersionEnum.mobile;
        final padding = isMobile ? 12.0 : 16.0;
        final gap = isMobile ? 8.0 : 10.0;
        final l10n = context.l10n;

        final entries = <({SettingsTab tab, IconData icon})>[
          (tab: SettingsTab.gameplay, icon: Icons.sports_esports_outlined),
          (tab: SettingsTab.audio, icon: Icons.volume_up_outlined),
          (tab: SettingsTab.notifications, icon: Icons.notifications_outlined),
          if (kDebugMode) (tab: SettingsTab.debug, icon: Icons.bug_report_outlined),
        ];

        return AppScrollbar(
          controller: _scrollController,
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverPadding(
                padding: EdgeInsets.all(padding),
                sliver: SliverList.list(
                  children: [
                    for (var i = 0; i < entries.length; i++) ...[
                      if (i > 0) SizedBox(height: gap),
                      _SettingsSectionButton(
                        icon: entries[i].icon,
                        label: entries[i].tab.localize(l10n),
                        onTap: () => context.read<NavigationBloc>().add(
                              NavigationEvent.settingsSectionOpened(entries[i].tab),
                            ),
                      ),
                    ],
                    SizedBox(height: gap),
                    _SettingsSectionButton(
                      icon: Icons.logout_outlined,
                      label: l10n.settingsExitGame,
                      onTap: () => _confirmExit(context),
                      showChevron: false,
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

class _SettingsSectionScreen extends StatelessWidget {
  const _SettingsSectionScreen({required this.section});

  final SettingsTab section;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AppLayoutBloc, AppLayoutState, AppVersionEnum>(
      selector: (state) => state.appVersion,
      builder: (context, appVersion) {
        final isMobile = appVersion == AppVersionEnum.mobile;
        final l10n = context.l10n;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 8 : 12,
                isMobile ? 8 : 10,
                isMobile ? 12 : 16,
                isMobile ? 10 : 12,
              ),
              child: Row(
                children: [
                  IconButton(
                    tooltip: l10n.settingsBack,
                    visualDensity: VisualDensity.compact,
                    style: IconButton.styleFrom(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      minimumSize: Size(isMobile ? 36 : 40, isMobile ? 36 : 40),
                      padding: EdgeInsets.all(isMobile ? 6 : 8),
                    ),
                    onPressed: () => context.read<NavigationBloc>().add(
                          const NavigationEvent.settingsSectionClosed(),
                        ),
                    icon: HugeIcon(
                      icon: HugeIcons.strokeRoundedCircleArrowLeft01,
                      size: isMobile ? 20 : 22,
                      color: context.color.titleText,
                      strokeWidth: 1.8,
                    ),
                  ),
                  SizedBox(width: isMobile ? 6 : 8),
                  Expanded(
                    child: Text(
                      section.localize(l10n),
                      style: context.styles.sectionHeaderTitle,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: _sectionBody(section)),
          ],
        );
      },
    );
  }

  Widget _sectionBody(SettingsTab section) => switch (section) {
        SettingsTab.gameplay => const SettingsGameplayContent(),
        SettingsTab.audio => const SettingsAudioContent(),
        SettingsTab.notifications => const SettingsNotificationsContent(),
        SettingsTab.debug => const SettingsDebugContent(),
      };
}

class _SettingsSectionButton extends StatelessWidget {
  const _SettingsSectionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.showChevron = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    return SectionCard(
      padding: EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icon, size: 20, color: color.titleText.withValues(alpha: 0.9)),
                const SizedBox(width: 12),
                Expanded(child: Text(label, style: context.styles.bodyLabel)),
                if (showChevron)
                  Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: color.primaryText.withValues(alpha: 0.55),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
