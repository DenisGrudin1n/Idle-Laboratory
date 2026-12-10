import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idle_laboratory/core/bloc/app_layout/app_layout_bloc.dart';
import 'package:idle_laboratory/core/enums/app_version_enum.dart';
import 'package:idle_laboratory/features/home/domain/models/achievement_toast_event.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/achievements/achievements_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/achievements/achievement_toast.dart';

/// Bottom-right overlay that queues Steam-style achievement toasts.
///
/// Listens to [AchievementsBloc] only (UI → BLoC); no services / getIt here.
class AchievementToastHost extends StatefulWidget {
  const AchievementToastHost({required this.child, super.key});

  final Widget child;

  @override
  State<AchievementToastHost> createState() => _AchievementToastHostState();
}

class _AchievementToastHostState extends State<AchievementToastHost> with TickerProviderStateMixin {
  static const _slideIn = Duration(milliseconds: 420);
  static const _hold = Duration(milliseconds: 3200);
  static const _slideOut = Duration(milliseconds: 360);

  final List<AchievementToastEvent> _queue = [];
  AchievementToastEvent? _current;
  var _busy = false;

  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _slideIn);
    // Rise from below into the bottom-right corner (not slide-in from the right).
    _slide = Tween<Offset>(begin: const Offset(0, 1.25), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _fade = CurvedAnimation(parent: _controller, curve: const Interval(0, 0.55, curve: Curves.easeOut));
    _scale = Tween<double>(begin: 0.96, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  void _enqueue(AchievementToastEvent event) {
    _queue.add(event);
    unawaited(_pump());
  }

  Future<void> _pump() async {
    if (_busy || !mounted) return;
    if (_queue.isEmpty) {
      setState(() => _current = null);
      return;
    }

    _busy = true;
    final next = _queue.removeAt(0);
    setState(() => _current = next);

    _controller.duration = _slideIn;
    await _controller.forward(from: 0);
    if (!mounted) return;

    await Future<void>.delayed(_hold);
    if (!mounted) return;

    _controller.duration = _slideOut;
    await _controller.reverse();
    if (!mounted) return;

    _busy = false;
    unawaited(_pump());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AchievementsBloc, AchievementsState>(
      listenWhen: (previous, current) =>
          current.latestToast != null && previous.toastNonce != current.toastNonce,
      listener: (context, state) {
        final toast = state.latestToast;
        if (toast != null) _enqueue(toast);
      },
      child: Stack(
        children: [
          widget.child,
          if (_current != null)
            Positioned(
              right: 0,
              bottom: 0,
              child: SafeArea(
                child: BlocSelector<AppLayoutBloc, AppLayoutState, AppVersionEnum>(
                  selector: (state) => state.appVersion,
                  builder: (context, appVersion) {
                    final isMobile = appVersion == AppVersionEnum.mobile;
                    final padding = EdgeInsets.fromLTRB(
                      isMobile ? 10 : 20,
                      0,
                      isMobile ? 10 : 20,
                      isMobile ? 10 : 20,
                    );
                    return Padding(
                      padding: padding,
                      child: SlideTransition(
                        position: _slide,
                        child: FadeTransition(
                          opacity: _fade,
                          child: ScaleTransition(
                            scale: _scale,
                            alignment: Alignment.bottomRight,
                            child: AchievementToastCard(event: _current!, isMobile: isMobile),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
