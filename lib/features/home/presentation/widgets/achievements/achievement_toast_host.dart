import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idle_laboratory/core/bloc/app_layout/app_layout_bloc.dart';
import 'package:idle_laboratory/core/enums/app_version_enum.dart';
import 'package:idle_laboratory/features/home/domain/models/achievement_toast_event.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/achievements/achievements_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/achievements/toast_queue/achievement_toast_queue_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/achievements/achievement_toast.dart';

/// Bottom-right overlay that plays queued Steam-style achievement toasts.
///
/// Owns only [AnimationController]; queue/current toast come from injectable BLoCs.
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

  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  AchievementToastQueueBloc? _queueBloc;
  int? _activeEpoch;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _slideIn);
    _slide = Tween<Offset>(begin: const Offset(0, 1.25), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _fade = CurvedAnimation(parent: _controller, curve: const Interval(0, 0.55, curve: Curves.easeOut));
    _scale = Tween<double>(begin: 0.96, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _queueBloc ??= context.read<AchievementToastQueueBloc>();
  }

  Future<void> _playPresentation(BuildContext context, {required int epoch}) async {
    _activeEpoch = epoch;

    _controller.duration = _slideIn;
    await _controller.forward(from: 0);
    if (!context.mounted) {
      _finishPresentationIfCurrent(epoch);
      return;
    }

    await Future<void>.delayed(_hold);
    if (!context.mounted) {
      _finishPresentationIfCurrent(epoch);
      return;
    }

    _controller.duration = _slideOut;
    await _controller.reverse();
    if (!context.mounted) {
      _finishPresentationIfCurrent(epoch);
      return;
    }

    _finishPresentationIfCurrent(epoch);
  }

  void _finishPresentationIfCurrent(int epoch) {
    final bloc = _queueBloc;
    if (bloc == null || bloc.isClosed) return;
    if (bloc.state.presentationEpoch != epoch) return;
    if (_activeEpoch == epoch) _activeEpoch = null;
    bloc.add(const AchievementToastQueueEvent.presentationFinished());
  }

  @override
  void dispose() {
    final epoch = _activeEpoch;
    _controller.dispose();
    final bloc = _queueBloc;
    if (bloc != null && !bloc.isClosed) {
      if (epoch != null && bloc.state.presentationEpoch == epoch) {
        bloc.add(const AchievementToastQueueEvent.presentationFinished());
      } else if (bloc.state.current != null || bloc.state.pending.isNotEmpty) {
        bloc.add(const AchievementToastQueueEvent.reset());
      }
    }
    _activeEpoch = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AchievementsBloc, AchievementsState>(
          listenWhen: (previous, current) =>
              current.latestToast != null && previous.toastNonce != current.toastNonce,
          listener: (context, state) {
            final toast = state.latestToast;
            if (toast == null) return;
            context.read<AchievementToastQueueBloc>().add(
                  AchievementToastQueueEvent.enqueue(toast),
                );
          },
        ),
        BlocListener<AchievementToastQueueBloc, AchievementToastQueueState>(
          listenWhen: (previous, current) =>
              current.current != null && previous.presentationEpoch != current.presentationEpoch,
          listener: (context, state) {
            unawaited(_playPresentation(context, epoch: state.presentationEpoch));
          },
        ),
      ],
      child: Stack(
        children: [
          widget.child,
          BlocSelector<AchievementToastQueueBloc, AchievementToastQueueState, AchievementToastEvent?>(
            selector: (state) => state.current,
            builder: (context, current) {
              if (current == null) return const SizedBox.shrink();
              return Positioned(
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
                              child: AchievementToastCard(event: current, isMobile: isMobile),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
