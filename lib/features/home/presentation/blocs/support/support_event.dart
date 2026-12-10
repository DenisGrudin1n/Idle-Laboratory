part of 'support_bloc.dart';

@freezed
abstract class SupportEvent with _$SupportEvent {
  const factory SupportEvent.openKoFi() = _OpenKoFi;
}
