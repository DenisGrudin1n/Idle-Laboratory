import 'package:flutter/material.dart';
import 'package:idle_laboratory/core/extensions/build_context_ext.dart';
import 'package:idle_laboratory/core/theme/theme_ext.dart';

class SettingsVolumeSliderRow extends StatelessWidget {
  const SettingsVolumeSliderRow({
    required this.label,
    required this.value,
    required this.enabled,
    required this.onChanged,
    required this.onEnabledChanged,
    super.key,
  });

  final String label;
  final double value;
  final bool enabled;
  final ValueChanged<double> onChanged;
  final ValueChanged<bool> onEnabledChanged;

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    final percent = (value * 100).round();
    final mutedStyle = context.styles.bodyLabel.copyWith(
      color: color.primaryText.withValues(alpha: enabled ? 0.7 : 0.4),
      fontWeight: FontWeight.w400,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: context.styles.bodyLabel.copyWith(
                  color: color.titleText.withValues(alpha: enabled ? 1 : 0.45),
                ),
              ),
            ),
            Text('$percent%', style: mutedStyle),
            const SizedBox(width: 10),
            SettingsOnOffChip(
              enabled: enabled,
              onTap: () => onEnabledChanged(!enabled),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: color.primary.withValues(alpha: enabled ? 0.85 : 0.35),
            inactiveTrackColor: color.primary.withValues(alpha: enabled ? 0.22 : 0.12),
            thumbColor: enabled ? color.titleText : color.primaryText.withValues(alpha: 0.35),
            overlayColor: color.primary.withValues(alpha: 0.12),
            disabledActiveTrackColor: color.primary.withValues(alpha: 0.28),
            disabledInactiveTrackColor: color.primary.withValues(alpha: 0.1),
            disabledThumbColor: color.primaryText.withValues(alpha: 0.3),
            trackHeight: 3,
          ),
          child: Slider(
            value: value.clamp(0.0, 1.0),
            onChanged: enabled ? onChanged : null,
          ),
        ),
      ],
    );
  }
}

/// Compact ON/OFF control with readable contrast on the dark lab theme.
class SettingsOnOffChip extends StatelessWidget {
  const SettingsOnOffChip({
    required this.enabled,
    required this.onTap,
    super.key,
  });

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    final accent = color.green;
    final border = enabled ? accent.withValues(alpha: 0.9) : color.primary.withValues(alpha: 0.35);
    final fill = enabled ? accent.withValues(alpha: 0.18) : color.drawerBackground.withValues(alpha: 0.55);
    final foreground = enabled ? accent : color.primaryText.withValues(alpha: 0.55);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          padding: const EdgeInsets.fromLTRB(8, 5, 10, 5),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border, width: 1.2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                enabled ? Icons.check_circle_rounded : Icons.remove_circle_outline_rounded,
                size: 14,
                color: foreground,
              ),
              const SizedBox(width: 5),
              Text(
                enabled ? context.l10n.on : context.l10n.off,
                style: TextStyle(
                  color: foreground,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SettingsToggleRow extends StatelessWidget {
  const SettingsToggleRow({
    required this.label,
    required this.value,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(label, style: context.styles.bodyLabel)),
        SettingsOnOffChip(enabled: value, onTap: onTap),
      ],
    );
  }
}

class SettingsPlaceholderTile extends StatelessWidget {
  const SettingsPlaceholderTile({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final muted = context.color.primaryText.withValues(alpha: 0.45);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: context.styles.bodyLabel.copyWith(color: muted, fontWeight: FontWeight.w400),
            ),
          ),
          Text(
            context.l10n.comingSoon,
            style: context.styles.bodyLabel.copyWith(
              color: muted,
              fontSize: 11,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
