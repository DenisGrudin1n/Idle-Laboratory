import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idle_laboratory/core/bloc/app_layout/app_layout_bloc.dart';
import 'package:idle_laboratory/core/constants/feedback_limits.dart';
import 'package:idle_laboratory/core/enums/app_version_enum.dart';
import 'package:idle_laboratory/core/enums/feedback_category.dart';
import 'package:idle_laboratory/core/enums/feedback_error_placement.dart';
import 'package:idle_laboratory/core/enums/feedback_validation_error.dart';
import 'package:idle_laboratory/core/extensions/build_context_ext.dart';
import 'package:idle_laboratory/core/extensions/feedback_category_ext.dart';
import 'package:idle_laboratory/core/extensions/feedback_validation_error_ext.dart';
import 'package:idle_laboratory/core/helper/get_it_service_locator.dart';
import 'package:idle_laboratory/core/theme/theme_ext.dart';
import 'package:idle_laboratory/core/widgets/action_button.dart';
import 'package:idle_laboratory/core/widgets/app_scrollbar.dart';
import 'package:idle_laboratory/core/widgets/app_text_field.dart';
import 'package:idle_laboratory/core/widgets/section_card.dart';
import 'package:idle_laboratory/features/home/domain/models/feedback_attachment.dart';
import 'package:idle_laboratory/features/home/domain/ports/feedback_image_pick_port.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/feedback/feedback_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/feedback/toast/feedback_toast_bloc.dart';
import 'package:idle_laboratory/l10n/app_localizations.dart';

/// Beta feedback form. Expects [FeedbackBloc] above (see [CellsScreen]).
class FeedbackContent extends StatefulWidget {
  const FeedbackContent({this.imagePicker, super.key});

  /// Injectable for tests; defaults to [getIt] [FeedbackImagePickPort].
  final FeedbackImagePickPort? imagePicker;

  @override
  State<FeedbackContent> createState() => _FeedbackContentState();
}

class _FeedbackContentState extends State<FeedbackContent> {
  final _scrollController = ScrollController();
  final _messageController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();

  FeedbackImagePickPort get _imagePicker =>
      widget.imagePicker ?? getIt<FeedbackImagePickPort>();

  @override
  void dispose() {
    _scrollController.dispose();
    _messageController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String? _errorFor(
    AppLocalizations l10n,
    List<FeedbackValidationError> errors,
    FeedbackErrorPlacement placement,
  ) {
    for (final error in errors) {
      if (error.placement == placement) return error.localize(l10n);
    }
    return null;
  }

  Future<void> _pickImage(BuildContext context) async {
    final bloc = context.read<FeedbackBloc>();
    if (bloc.state.attachments.length >= FeedbackLimits.maxAttachments) return;
    if (bloc.state.isSubmitting) return;

    try {
      final result = await _imagePicker.pickFromGallery();
      if (!context.mounted) return;

      switch (result) {
        case FeedbackImagePickCancelled():
          return;
        case FeedbackImagePickTooLarge():
          bloc.add(
            const FeedbackEvent.surfaceValidation(FeedbackValidationError.attachmentTooLarge),
          );
        case FeedbackImagePicked(:final attachment):
          bloc.add(FeedbackEvent.attachmentAdded(attachment));
      }
    } on Object catch (error, stackTrace) {
      // Picker cancelled / platform denied — stay quiet in UI; log for TestFlight.
      developer.log(
        'image picker failed',
        name: 'idle_laboratory.feedback',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  String? _formStatusText(AppLocalizations l10n, FeedbackState state) {
    if (state.showValidation) {
      for (final error in state.validationErrors) {
        if (error.placement == FeedbackErrorPlacement.form) {
          return error.localize(l10n);
        }
      }
    }
    if (state.submitFailed) {
      return state.hasQueued ? l10n.feedbackSendFailedQueued : l10n.feedbackSendFailed;
    }
    return null;
  }

  bool _chromeChanged(FeedbackState previous, FeedbackState current) {
    return previous.category != current.category ||
        previous.attachments != current.attachments ||
        previous.isSubmitting != current.isSubmitting ||
        previous.canSubmit != current.canSubmit ||
        previous.didSucceed != current.didSucceed ||
        previous.submitFailed != current.submitFailed ||
        previous.showValidation != current.showValidation ||
        previous.validationErrors != current.validationErrors ||
        previous.hasQueued != current.hasQueued;
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AppLayoutBloc, AppLayoutState, AppVersionEnum>(
      selector: (state) => state.appVersion,
      builder: (context, appVersion) {
        final isMobile = appVersion == AppVersionEnum.mobile;
        final padding = isMobile ? 12.0 : 20.0;
        final sectionGap = isMobile ? 14.0 : 18.0;
        final fieldGap = isMobile ? 10.0 : 12.0;
        final labelGap = isMobile ? 6.0 : 8.0;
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
                      padding: EdgeInsets.all(padding),
                      child: BlocConsumer<FeedbackBloc, FeedbackState>(
                        listenWhen: (previous, current) =>
                            previous.didSucceed != current.didSucceed && current.didSucceed,
                        listener: (context, state) {
                          if (!state.didSucceed) return;
                          _messageController.clear();
                          _nameController.clear();
                          _emailController.clear();
                          context.read<FeedbackToastBloc>().add(
                                FeedbackToastEvent.enqueue(l10n.feedbackSendSuccess),
                              );
                        },
                        // Avoid rebuilding TextFields on every keystroke — that was
                        // dropping focus / eating input on desktop.
                        buildWhen: _chromeChanged,
                        builder: (context, state) {
                          final readOnly = state.isSubmitting;
                          final errors = state.showValidation
                              ? state.validationErrors
                              : const <FeedbackValidationError>[];
                          final nameError = _errorFor(l10n, errors, FeedbackErrorPlacement.name);
                          final emailError = _errorFor(l10n, errors, FeedbackErrorPlacement.email);
                          final messageError =
                              _errorFor(l10n, errors, FeedbackErrorPlacement.message);
                          final attachmentsError =
                              _errorFor(l10n, errors, FeedbackErrorPlacement.attachments);
                          final formStatus = _formStatusText(l10n, state);
                          final formStatusIsError = formStatus != null;
                          final canAddImage =
                              !readOnly && state.attachments.length < FeedbackLimits.maxAttachments;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(l10n.feedbackTitle, style: context.styles.sectionHeaderTitle),
                              SizedBox(height: isMobile ? 8 : 10),
                              Text(
                                l10n.feedbackBody,
                                style: context.styles.bodyLabel.copyWith(
                                  fontWeight: FontWeight.w400,
                                  height: 1.4,
                                ),
                              ),
                              SizedBox(height: isMobile ? 6 : 8),
                              Text(
                                l10n.feedbackPrivacyNote,
                                style: context.styles.bodyLabel.copyWith(
                                  fontWeight: FontWeight.w400,
                                  height: 1.35,
                                  fontSize: isMobile ? 11 : 12,
                                  color: context.color.primaryText.withValues(alpha: 0.7),
                                ),
                              ),
                              SizedBox(height: sectionGap),
                              Text(l10n.feedbackCategoryLabel, style: context.styles.bodyLabel),
                              SizedBox(height: labelGap),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final category in FeedbackCategory.values)
                                    _FeedbackCategoryChip(
                                      label: category.localize(l10n),
                                      selected: state.category == category,
                                      enabled: !readOnly,
                                      onTap: () => context.read<FeedbackBloc>().add(
                                            FeedbackEvent.categoryChanged(category),
                                          ),
                                    ),
                                ],
                              ),
                              SizedBox(height: sectionGap),
                              AppTextField(
                                key: const ValueKey('feedback_name_field'),
                                controller: _nameController,
                                label: l10n.feedbackNameLabel,
                                hint: l10n.feedbackNameHint,
                                labelGap: labelGap,
                                dense: true,
                                readOnly: readOnly,
                                enabled: !readOnly,
                                textCapitalization: TextCapitalization.words,
                                maxLength: FeedbackLimits.maxNameLength,
                                errorText: nameError,
                                onChanged: (value) => context.read<FeedbackBloc>().add(
                                      FeedbackEvent.nameChanged(value),
                                    ),
                              ),
                              SizedBox(height: fieldGap),
                              AppTextField(
                                key: const ValueKey('feedback_email_field'),
                                controller: _emailController,
                                label: l10n.feedbackEmailLabel,
                                hint: l10n.feedbackEmailHint,
                                labelGap: labelGap,
                                dense: true,
                                readOnly: readOnly,
                                enabled: !readOnly,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                maxLength: FeedbackLimits.maxEmailLength,
                                errorText: emailError,
                                onChanged: (value) => context.read<FeedbackBloc>().add(
                                      FeedbackEvent.emailChanged(value),
                                    ),
                              ),
                              SizedBox(height: fieldGap),
                              AppTextField(
                                key: const ValueKey('feedback_message_field'),
                                controller: _messageController,
                                label: l10n.feedbackMessageLabel,
                                hint: l10n.feedbackMessageHint,
                                labelGap: labelGap,
                                readOnly: readOnly,
                                enabled: !readOnly,
                                minLines: isMobile ? 5 : 6,
                                maxLines: 10,
                                maxLength: FeedbackLimits.maxMessageLength,
                                errorText: messageError,
                                onChanged: (value) => context.read<FeedbackBloc>().add(
                                      FeedbackEvent.messageChanged(value),
                                    ),
                              ),
                              SizedBox(height: fieldGap),
                              Text(l10n.feedbackAttachmentsLabel, style: context.styles.bodyLabel),
                              SizedBox(height: labelGap),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  for (final attachment in state.attachments)
                                    _FeedbackAttachmentThumb(
                                      attachment: attachment,
                                      size: isMobile ? 72.0 : 88.0,
                                      readOnly: readOnly,
                                      onRemove: () => context.read<FeedbackBloc>().add(
                                            FeedbackEvent.attachmentRemoved(attachment.id),
                                          ),
                                    ),
                                  if (canAddImage)
                                    _FeedbackAddImageButton(
                                      label: l10n.feedbackAddImage,
                                      isMobile: isMobile,
                                      onTap: () => _pickImage(context),
                                    ),
                                ],
                              ),
                              if (attachmentsError != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  attachmentsError,
                                  style: context.styles.bodyLabel.copyWith(
                                    color: context.color.supportNavIcon,
                                    fontWeight: FontWeight.w400,
                                    fontSize: 11,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                              SizedBox(height: sectionGap),
                              if (formStatus != null) ...[
                                Text(
                                  formStatus,
                                  style: context.styles.bodyLabel.copyWith(
                                    color: formStatusIsError
                                        ? context.color.supportNavIcon
                                        : context.color.green,
                                    fontWeight:
                                        formStatusIsError ? FontWeight.w400 : FontWeight.w600,
                                    fontSize: formStatusIsError ? 11 : null,
                                    height: 1.35,
                                  ),
                                ),
                                SizedBox(height: isMobile ? 8 : 10),
                              ],
                              ActionButton(
                                icon: state.isSubmitting ? Icons.hourglass_top : Icons.send,
                                label:
                                    state.isSubmitting ? l10n.feedbackSending : l10n.feedbackSend,
                                isEnabled: state.canSubmit,
                                onTap: () => context.read<FeedbackBloc>().add(
                                      const FeedbackEvent.submit(),
                                    ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: isMobile ? 12 : 16,
                                  vertical: isMobile ? 10 : 12,
                                ),
                                fontSize: isMobile ? 12 : 13,
                                iconSize: isMobile ? 16 : 18,
                                borderRadius: 8,
                              ),
                              if (state.hasQueued && !state.isSubmitting) ...[
                                SizedBox(height: isMobile ? 8 : 10),
                                ActionButton(
                                  icon: Icons.cloud_upload_outlined,
                                  label: l10n.feedbackRetryQueued,
                                  onTap: () => context.read<FeedbackBloc>().add(
                                        const FeedbackEvent.retryQueued(),
                                      ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: isMobile ? 12 : 16,
                                    vertical: isMobile ? 10 : 12,
                                  ),
                                  fontSize: isMobile ? 12 : 13,
                                  iconSize: isMobile ? 16 : 18,
                                  borderRadius: 8,
                                  enabledColor: context.color.drawerBackground,
                                ),
                              ],
                            ],
                          );
                        },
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

class _FeedbackCategoryChip extends StatelessWidget {
  const _FeedbackCategoryChip({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    final borderColor = selected
        ? color.primary.withValues(alpha: 0.85)
        : color.primary.withValues(alpha: 0.22);
    final fill = selected
        ? color.primary.withValues(alpha: 0.22)
        : color.background.withValues(alpha: 0.4);
    final textColor = selected ? color.titleText : color.primaryText.withValues(alpha: 0.75);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor, width: selected ? 1.5 : 1),
          ),
          child: Text(
            label,
            style: context.styles.bodyLabel.copyWith(
              color: textColor,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedbackAddImageButton extends StatelessWidget {
  const _FeedbackAddImageButton({
    required this.label,
    required this.isMobile,
    required this.onTap,
  });

  final String label;
  final bool isMobile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    final size = isMobile ? 72.0 : 88.0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color.background.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.primary.withValues(alpha: 0.28)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_photo_alternate_outlined,
                size: isMobile ? 22 : 24,
                color: color.primaryText.withValues(alpha: 0.85),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.styles.bodyLabel.copyWith(
                    fontSize: isMobile ? 10 : 11,
                    fontWeight: FontWeight.w500,
                    color: color.primaryText.withValues(alpha: 0.85),
                    height: 1.15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedbackAttachmentThumb extends StatelessWidget {
  const _FeedbackAttachmentThumb({
    required this.attachment,
    required this.size,
    required this.readOnly,
    required this.onRemove,
  });

  final FeedbackAttachment attachment;
  final double size;
  final bool readOnly;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: context.color.primary.withValues(alpha: 0.25)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: Image.memory(
              attachment.bytes,
              width: size,
              height: size,
              fit: BoxFit.cover,
            ),
          ),
        ),
        if (!readOnly)
          Positioned(
            top: -6,
            right: -6,
            child: Material(
              color: context.color.drawerBackground,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onRemove,
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Icon(
                    Icons.close,
                    size: 16,
                    color: context.color.titleText.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
