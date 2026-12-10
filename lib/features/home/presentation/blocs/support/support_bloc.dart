import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idle_laboratory/core/bloc/safe_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/support/support_link_launcher.dart';
import 'package:injectable/injectable.dart';

part 'support_event.dart';
part 'support_state.dart';
part 'support_bloc.freezed.dart';

@injectable
class SupportBloc extends SafeBloc<SupportEvent, SupportState> {
  SupportBloc(this._launcher) : super(const SupportState()) {
    on<_OpenKoFi>(_onOpenKoFi);
  }

  final SupportLinkLauncher _launcher;

  Future<void> _onOpenKoFi(_OpenKoFi event, Emitter<SupportState> emit) async {
    if (state.isOpening) return;
    emit(state.copyWith(isOpening: true, lastOpenFailed: false));
    final opened = await _launcher.openKoFi();
    emit(state.copyWith(isOpening: false, lastOpenFailed: !opened));
  }
}
