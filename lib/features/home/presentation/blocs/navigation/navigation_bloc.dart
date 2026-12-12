import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idle_laboratory/core/bloc/safe_bloc.dart';
import 'package:idle_laboratory/core/enums/cells_tab.dart';
import 'package:idle_laboratory/core/enums/crafting_tab.dart';
import 'package:idle_laboratory/core/enums/main_navigation_tab.dart';
import 'package:idle_laboratory/core/enums/settings_tab.dart';
import 'package:injectable/injectable.dart';

part 'navigation_event.dart';
part 'navigation_state.dart';
part 'navigation_bloc.freezed.dart';

@injectable
class NavigationBloc extends SafeBloc<NavigationEvent, NavigationState> {
  NavigationBloc() : super(const NavigationState()) {
    on<_MainTabChanged>(_onMainTabChanged);
    on<_CellsTabChanged>((event, emit) => emit(state.copyWith(cellsTab: event.cellsTab)));
    on<_CraftingTabChanged>((event, emit) => emit(state.copyWith(craftingTab: event.craftingTab)));
    on<_SettingsSectionOpened>(
      (event, emit) => emit(state.copyWith(settingsSection: event.section)),
    );
    on<_SettingsSectionClosed>((event, emit) => emit(state.copyWith(settingsSection: null)));
  }

  void _onMainTabChanged(_MainTabChanged event, Emitter<NavigationState> emit) {
    // Re-tapping Settings while already there returns to the hub.
    if (event.mainTab == MainNavigationTab.settings &&
        state.mainTab == MainNavigationTab.settings) {
      emit(state.copyWith(settingsSection: null));
      return;
    }

    final leavingSettings = event.mainTab != MainNavigationTab.settings;
    emit(
      state.copyWith(
        mainTab: event.mainTab,
        settingsSection: leavingSettings ? null : state.settingsSection,
      ),
    );
  }
}
