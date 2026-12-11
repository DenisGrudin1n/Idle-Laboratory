import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idle_laboratory/core/enums/feedback_category.dart';
import 'package:idle_laboratory/core/enums/feedback_validation_error.dart';
import 'package:idle_laboratory/core/exceptions/feedback_validation_exception.dart';
import 'package:idle_laboratory/core/utils/feedback_form_validators.dart';
import 'package:idle_laboratory/features/home/domain/exceptions/feedback_transport_exceptions.dart';
import 'package:idle_laboratory/features/home/domain/models/feedback_attachment.dart';
import 'package:idle_laboratory/features/home/domain/services/feedback_service.dart';
import 'package:injectable/injectable.dart';

part 'feedback_event.dart';
part 'feedback_state.dart';
part 'feedback_bloc.freezed.dart';

@injectable
class FeedbackBloc extends Bloc<FeedbackEvent, FeedbackState> {
  FeedbackBloc(this._feedbackService) : super(const FeedbackState()) {
    on<_MessageChanged>(_onMessageChanged);
    on<_NameChanged>(_onNameChanged);
    on<_EmailChanged>(_onEmailChanged);
    on<_CategoryChanged>(_onCategoryChanged);
    on<_AttachmentAdded>(_onAttachmentAdded);
    on<_AttachmentRemoved>(_onAttachmentRemoved);
    on<_Submit>(_onSubmit);
    on<_RetryQueued>(_onRetryQueued);
    on<_ClearStatus>(_onClearStatus);
    on<_SurfaceValidation>(_onSurfaceValidation);
  }

  final FeedbackService _feedbackService;

  FeedbackState _withClearedStatus(FeedbackState base) => base.copyWith(
        submitFailed: false,
        didSucceed: false,
        validationErrors: const [],
      );

  void _onMessageChanged(_MessageChanged event, Emitter<FeedbackState> emit) {
    emit(_withClearedStatus(state).copyWith(message: event.message));
  }

  void _onNameChanged(_NameChanged event, Emitter<FeedbackState> emit) {
    emit(_withClearedStatus(state).copyWith(name: event.name));
  }

  void _onEmailChanged(_EmailChanged event, Emitter<FeedbackState> emit) {
    emit(_withClearedStatus(state).copyWith(email: event.email));
  }

  void _onCategoryChanged(_CategoryChanged event, Emitter<FeedbackState> emit) {
    emit(_withClearedStatus(state).copyWith(category: event.category));
  }

  void _onAttachmentAdded(_AttachmentAdded event, Emitter<FeedbackState> emit) {
    emit(
      _withClearedStatus(state).copyWith(
        attachments: [...state.attachments, event.attachment],
      ),
    );
  }

  void _onAttachmentRemoved(_AttachmentRemoved event, Emitter<FeedbackState> emit) {
    emit(
      _withClearedStatus(state).copyWith(
        attachments: state.attachments.where((a) => a.id != event.id).toList(),
      ),
    );
  }

  Future<void> _onSubmit(_Submit event, Emitter<FeedbackState> emit) async {
    emit(_withClearedStatus(state).copyWith(showValidation: true));
    final validationErrors = _feedbackService.validate(
      message: state.message,
      name: state.name,
      email: state.email,
      attachments: state.attachments,
    );
    if (validationErrors.isNotEmpty) {
      emit(state.copyWith(validationErrors: validationErrors, isSubmitting: false));
      return;
    }

    emit(state.copyWith(isSubmitting: true));
    try {
      await _feedbackService.submit(
        message: state.message,
        name: state.name,
        email: state.email,
        category: state.category,
        attachments: state.attachments,
      );
      emit(const FeedbackState(didSucceed: true));
    } on FeedbackValidationException catch (error) {
      emit(
        state.copyWith(
          isSubmitting: false,
          showValidation: true,
          validationErrors: error.errors,
          hasQueued: _feedbackService.hasQueued,
        ),
      );
    } on FeedbackSubmitException {
      emit(
        state.copyWith(
          isSubmitting: false,
          submitFailed: true,
          hasQueued: false,
        ),
      );
    } on Object {
      emit(
        state.copyWith(
          isSubmitting: false,
          submitFailed: true,
          hasQueued: _feedbackService.hasQueued,
        ),
      );
    }
  }

  Future<void> _onRetryQueued(_RetryQueued event, Emitter<FeedbackState> emit) async {
    if (!_feedbackService.hasQueued) {
      emit(state.copyWith(hasQueued: false, isSubmitting: false));
      return;
    }
    emit(_withClearedStatus(state).copyWith(isSubmitting: true, showValidation: true));
    try {
      final flushed = await _feedbackService.flushQueue();
      if (!flushed) {
        emit(state.copyWith(isSubmitting: false, hasQueued: false));
        return;
      }
      emit(const FeedbackState(didSucceed: true));
    } on FeedbackValidationException catch (error) {
      emit(
        state.copyWith(
          isSubmitting: false,
          showValidation: true,
          validationErrors: error.errors,
          hasQueued: _feedbackService.hasQueued,
        ),
      );
    } on FeedbackSubmitException {
      emit(
        state.copyWith(
          isSubmitting: false,
          submitFailed: true,
          hasQueued: _feedbackService.hasQueued,
        ),
      );
    } on Object {
      emit(
        state.copyWith(
          isSubmitting: false,
          submitFailed: true,
          hasQueued: _feedbackService.hasQueued,
        ),
      );
    }
  }

  void _onClearStatus(_ClearStatus event, Emitter<FeedbackState> emit) {
    emit(_withClearedStatus(state));
  }

  void _onSurfaceValidation(_SurfaceValidation event, Emitter<FeedbackState> emit) {
    emit(
      _withClearedStatus(state).copyWith(
        showValidation: true,
        validationErrors: [event.error],
      ),
    );
  }
}
