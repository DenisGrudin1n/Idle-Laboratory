import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:idle_laboratory/core/debug/widget_rebuild_profiler.dart';
import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

/// Owns the debug overlay refresh timer; [RebuildProfilerBloc] only mirrors [counts$].
@lazySingleton
class RebuildProfilerService {
  RebuildProfilerService();

  static const _refreshInterval = Duration(milliseconds: 250);

  final BehaviorSubject<Map<String, int>> _countsSubject =
      BehaviorSubject<Map<String, int>>.seeded(const {});
  Timer? _refreshTimer;
  var _watching = false;

  Stream<Map<String, int>> get counts$ => _countsSubject.stream.distinct();
  Map<String, int> get currentCounts => _countsSubject.value;

  void startWatching() {
    if (!kDebugMode || _watching) return;
    _watching = true;
    WidgetRebuildProfiler.instance.start();
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(_refreshInterval, (_) {
      if (!_watching) return;
      _countsSubject.add(WidgetRebuildProfiler.instance.snapshot);
    });
  }

  void stopWatching() {
    if (!_watching) return;
    _watching = false;
    _refreshTimer?.cancel();
    _refreshTimer = null;
    WidgetRebuildProfiler.instance.stop();
    _countsSubject.add(const {});
  }

  @disposeMethod
  void dispose() {
    stopWatching();
    _countsSubject.close();
  }
}
