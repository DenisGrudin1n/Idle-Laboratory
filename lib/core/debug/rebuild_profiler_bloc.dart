import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idle_laboratory/core/bloc/safe_bloc.dart';
import 'package:idle_laboratory/core/debug/widget_rebuild_profiler.dart';
import 'package:injectable/injectable.dart';

part 'rebuild_profiler_event.dart';
part 'rebuild_profiler_state.dart';
part 'rebuild_profiler_bloc.freezed.dart';

/// Debug-only rebuild counts for [RebuildProfilerOverlay].
@injectable
class RebuildProfilerBloc extends SafeBloc<RebuildProfilerEvent, RebuildProfilerState> {
  RebuildProfilerBloc() : super(const RebuildProfilerState()) {
    on<_Started>(_onStarted);
    on<_Tick>(_onTick);
  }

  Timer? _refreshTimer;

  Future<void> _onStarted(_Started event, Emitter<RebuildProfilerState> emit) async {
    if (_refreshTimer != null) return;
    WidgetRebuildProfiler.instance.start();
    _refreshTimer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!isAlive) return;
      add(const RebuildProfilerEvent.tick());
    });
  }

  void _onTick(_Tick event, Emitter<RebuildProfilerState> emit) {
    emit(RebuildProfilerState(counts: WidgetRebuildProfiler.instance.snapshot));
  }

  @override
  Future<void> close() async {
    _refreshTimer?.cancel();
    _refreshTimer = null;
    WidgetRebuildProfiler.instance.stop();
    return super.close();
  }
}
