import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idle_laboratory/core/bloc/safe_bloc.dart';
import 'package:idle_laboratory/core/debug/rebuild_profiler_service.dart';
import 'package:injectable/injectable.dart';

part 'rebuild_profiler_event.dart';
part 'rebuild_profiler_state.dart';
part 'rebuild_profiler_bloc.freezed.dart';

/// Debug-only rebuild counts for [RebuildProfilerOverlay].
@injectable
class RebuildProfilerBloc extends SafeBloc<RebuildProfilerEvent, RebuildProfilerState> {
  RebuildProfilerBloc(this._service) : super(const RebuildProfilerState()) {
    on<_Started>(_onStarted);
    on<_CountsUpdated>(_onCountsUpdated);
  }

  final RebuildProfilerService _service;
  StreamSubscription<Map<String, int>>? _countsSub;

  Future<void> _onStarted(_Started event, Emitter<RebuildProfilerState> emit) async {
    if (!kDebugMode || _countsSub != null) return;
    _service.startWatching();
    emit(RebuildProfilerState(counts: _service.currentCounts));
    _countsSub = _service.counts$.listen((counts) {
      if (!isAlive) return;
      add(RebuildProfilerEvent.countsUpdated(counts));
    });
  }

  void _onCountsUpdated(_CountsUpdated event, Emitter<RebuildProfilerState> emit) {
    emit(RebuildProfilerState(counts: event.counts));
  }

  @override
  Future<void> close() async {
    await _countsSub?.cancel();
    _countsSub = null;
    _service.stopWatching();
    return super.close();
  }
}
