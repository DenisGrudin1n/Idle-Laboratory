import 'package:flutter/widgets.dart';
import 'package:idle_laboratory/features/home/domain/services/app_lifecycle_service.dart';

/// Bridges [WidgetsBindingObserver] to Flutter-free [AppLifecycleService].
class AppLifecycleObserver with WidgetsBindingObserver {
  /// Attaches a single process-wide observer (idempotent replace).
  factory AppLifecycleObserver.attach(AppLifecycleService service) {
    _instance?.detach();
    return _instance = AppLifecycleObserver._(service);
  }

  AppLifecycleObserver._(this._service) {
    WidgetsBinding.instance.addObserver(this);
  }

  final AppLifecycleService _service;

  static AppLifecycleObserver? _instance;

  void detach() {
    WidgetsBinding.instance.removeObserver(this);
    if (identical(_instance, this)) _instance = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.inactive:
        // Focus blips on desktop/macOS — keep playtime running.
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        _service.handlePausedOrHidden();
      case AppLifecycleState.resumed:
        _service.handleResumed();
      case AppLifecycleState.detached:
        _service.handleDetached();
    }
  }
}
