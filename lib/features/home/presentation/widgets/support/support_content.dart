import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:idle_laboratory/core/bloc/app_layout/app_layout_bloc.dart';
import 'package:idle_laboratory/core/enums/app_version_enum.dart';
import 'package:idle_laboratory/core/extensions/build_context_ext.dart';
import 'package:idle_laboratory/core/theme/theme_ext.dart';
import 'package:idle_laboratory/core/widgets/app_scrollbar.dart';
import 'package:idle_laboratory/core/widgets/section_card.dart';
import 'package:idle_laboratory/features/home/presentation/support/support_link_launcher.dart';

class SupportContent extends StatefulWidget {
  const SupportContent({this.launcher = const SupportLinkLauncher(), super.key});

  final SupportLinkLauncher launcher;

  @override
  State<SupportContent> createState() => _SupportContentState();
}

class _SupportContentState extends State<SupportContent> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onTip() {
    unawaited(widget.launcher.openKoFi());
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AppLayoutBloc, AppLayoutState, AppVersionEnum>(
      selector: (state) => state.appVersion,
      builder: (context, appVersion) {
        final isMobile = appVersion == AppVersionEnum.mobile;
        final padding = isMobile ? 12.0 : 20.0;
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
                    Text(l10n.supportTitle, style: context.styles.sectionHeaderTitle),
                    SizedBox(height: isMobile ? 8 : 10),
                    Text(
                      l10n.supportBody,
                      style: context.styles.bodyLabel.copyWith(fontWeight: FontWeight.w400, height: 1.4),
                    ),
                    SizedBox(height: isMobile ? 14 : 18),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _KoFiTipButton(label: l10n.supportTipCta, isMobile: isMobile, onTap: _onTip),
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

/// Cream tip CTA with a Ko-fi-style cup (charcoal stroke + small red heart).
class _KoFiTipButton extends StatelessWidget {
  const _KoFiTipButton({required this.label, required this.isMobile, required this.onTap});

  final String label;
  final bool isMobile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    final cupSize = isMobile ? 22.0 : 26.0;
    final fontSize = isMobile ? 12.0 : 14.0;
    const radius = 8.0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Ink(
          decoration: BoxDecoration(
            color: color.koFiButtonBackground,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: color.koFiButtonForeground.withValues(alpha: 0.22), width: 1.2),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 14 : 18, vertical: isMobile ? 10 : 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: cupSize,
                  height: cupSize,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      HugeIcon(
                        icon: HugeIcons.strokeRoundedCoffee02,
                        size: cupSize,
                        color: color.koFiButtonForeground,
                        strokeWidth: 1.85,
                      ),
                      // Ko-fi accent: small heart inside the cup, not a fully red glyph.
                      Positioned(
                        top: cupSize * 0.34,
                        child: Icon(Icons.favorite, size: cupSize * 0.32, color: color.supportNavIcon),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: isMobile ? 8 : 10),
                Text(
                  label,
                  style: TextStyle(color: color.koFiButtonForeground, fontSize: fontSize, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
