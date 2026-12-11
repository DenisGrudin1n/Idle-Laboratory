import 'package:flutter/material.dart';
import 'package:idle_laboratory/core/extensions/build_context_ext.dart';
import 'package:idle_laboratory/core/theme/theme_ext.dart';

class SettingsVolumeSliderRow extends StatelessWidget {
  const SettingsVolumeSliderRow({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    final percent = (value * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: context.styles.bodyLabel)),
            Text(
              '$percent%',
              style: context.styles.bodyLabel.copyWith(
                color: color.primaryText.withValues(alpha: 0.7),
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: color.primary.withValues(alpha: 0.85),
            inactiveTrackColor: color.primary.withValues(alpha: 0.22),
            thumbColor: color.titleText,
            overlayColor: color.primary.withValues(alpha: 0.12),
            trackHeight: 3,
          ),
          child: Slider(
            value: value.clamp(0.0, 1.0),
            onChanged: onChanged,
          ),
        ),
      ],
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
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: value ? context.color.primary : context.color.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              value ? context.l10n.on : context.l10n.off,
              style: context.styles.buttonLabel,
            ),
          ),
        ),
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
