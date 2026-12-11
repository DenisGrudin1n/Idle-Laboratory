import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:idle_laboratory/core/theme/theme_ext.dart';

/// Themed single/multi-line text field with optional label, error, and counter.
///
/// Counter + error sit under the box (not inside Material's built-in counter).
class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.controller,
    this.label,
    this.hint,
    this.onChanged,
    this.errorText,
    this.maxLength,
    this.minLines,
    this.maxLines = 1,
    this.readOnly = false,
    this.enabled = true,
    this.dense = false,
    this.showCounter = true,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.labelGap = 8,
    this.focusNode,
    super.key,
  });

  final TextEditingController controller;
  final String? label;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final int? maxLength;
  final int? minLines;
  final int maxLines;
  final bool readOnly;
  final bool enabled;
  final bool dense;
  final bool showCounter;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final double labelGap;
  final FocusNode? focusNode;

  bool get _showFooter => errorText != null || (showCounter && maxLength != null);

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    final radius = BorderRadius.circular(8);
    final hasError = errorText != null;
    final borderSide = BorderSide(
      color: hasError
          ? color.supportNavIcon.withValues(alpha: 0.7)
          : color.primary.withValues(alpha: 0.22),
    );
    final focusedSide = BorderSide(
      color: hasError ? color.supportNavIcon : color.primary.withValues(alpha: 0.7),
      width: 1.5,
    );

    final field = TextField(
      controller: controller,
      focusNode: focusNode,
      readOnly: readOnly,
      enabled: enabled,
      minLines: minLines,
      maxLines: maxLines,
      maxLength: maxLength,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      autofillHints: autofillHints,
      inputFormatters: inputFormatters,
      cursorColor: color.titleText,
      onChanged: onChanged,
      style: context.styles.bodyLabel.copyWith(
        fontWeight: FontWeight.w400,
        color: color.titleText,
        height: 1.35,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: context.styles.bodyLabel.copyWith(
          fontWeight: FontWeight.w400,
          color: color.primaryText.withValues(alpha: 0.45),
        ),
        counterText: '',
        filled: true,
        fillColor: color.background.withValues(alpha: 0.55),
        isDense: dense,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 12,
          vertical: dense ? 12 : 14,
        ),
        border: OutlineInputBorder(borderRadius: radius, borderSide: borderSide),
        enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: borderSide),
        disabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: color.primary.withValues(alpha: 0.12)),
        ),
        focusedBorder: OutlineInputBorder(borderRadius: radius, borderSide: focusedSide),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null) ...[
          Text(label!, style: context.styles.bodyLabel),
          SizedBox(height: labelGap),
        ],
        field,
        if (_showFooter)
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) => _AppTextFieldFooter(
              currentLength: controller.text.length,
              maxLength: maxLength,
              showCounter: showCounter && maxLength != null,
              errorText: errorText,
            ),
          ),
      ],
    );
  }
}

class _AppTextFieldFooter extends StatelessWidget {
  const _AppTextFieldFooter({
    required this.currentLength,
    required this.showCounter,
    this.maxLength,
    this.errorText,
  });

  final int currentLength;
  final int? maxLength;
  final bool showCounter;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (errorText != null)
            Expanded(
              child: Text(
                errorText!,
                style: context.styles.bodyLabel.copyWith(
                  color: color.supportNavIcon,
                  fontWeight: FontWeight.w400,
                  fontSize: 11,
                  height: 1.3,
                ),
              ),
            )
          else
            const Spacer(),
          if (showCounter && maxLength != null)
            Text(
              '$currentLength/$maxLength',
              style: context.styles.bodyLabel.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: color.primaryText.withValues(alpha: 0.55),
                height: 1.15,
              ),
            ),
        ],
      ),
    );
  }
}
