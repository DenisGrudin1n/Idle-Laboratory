import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idle_laboratory/core/bloc/safe_bloc.dart';
import 'package:idle_laboratory/core/enums/research_material_id.dart';
import 'package:injectable/injectable.dart';

part 'storage_badge_event.dart';
part 'storage_badge_state.dart';
part 'storage_badge_bloc.freezed.dart';

@injectable
class StorageBadgeBloc extends SafeBloc<StorageBadgeEvent, StorageBadgeState> {
  StorageBadgeBloc() : super(const StorageBadgeState()) {
    on<_ShowMaterial>(_onShowMaterial);
  }

  void _onShowMaterial(_ShowMaterial event, Emitter<StorageBadgeState> emit) {
    emit(
      state.copyWith(
        materialId: event.materialId,
        timestamp: event.timestamp,
      ),
    );
  }
}
