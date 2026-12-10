part of 'support_bloc.dart';

@freezed
abstract class SupportState with _$SupportState {
  const factory SupportState({
    @Default(false) bool isOpening,
    @Default(false) bool lastOpenFailed,
  }) = _SupportState;
}
