import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:idle_laboratory/core/bloc/app_layout/app_layout_bloc.dart';
import 'package:idle_laboratory/core/enums/app_version_enum.dart';
import 'package:idle_laboratory/core/theme/theme_ext.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/feedback/toast/feedback_toast_bloc.dart';

/// Top-center overlay for feedback success toasts (slide + fade).
///
/// Owns only [AnimationController]; message/queue come from [FeedbackToastBloc].
class FeedbackToastHost extends StatefulWidget {
  const FeedbackToastHost({required this.child, super.key});

  final Widget child;

  @override
  State<FeedbackToastHost> createState() => _FeedbackToastHostState();
}

class _FeedbackToastHostState extends State<FeedbackToastHost> with TickerProviderStateMixin {
  static const _slideIn = Duration(milliseconds: 380);
  static const _hold = Duration(milliseconds: 2800);
  static const _slideOut = Duration(milliseconds: 300);

  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  FeedbackToastBloc? _toastBloc;
  int? _activeEpoch;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _slideIn);
    _slide = Tween<Offset>(
      begin: const Offset(0, -1.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.6, curve: Curves.easeOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _toastBloc ??= context.read<FeedbackToastBloc>();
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
    final bloc = _toastBloc;
    if (bloc == null || bloc.isClosed) return;
    if (bloc.state.presentationEpoch != epoch) return;
    if (_activeEpoch == epoch) _activeEpoch = null;
    bloc.add(const FeedbackToastEvent.presentationFinished());
  }

  @override
  void dispose() {
    final epoch = _activeEpoch;
    _controller.dispose();
    final bloc = _toastBloc;
    if (bloc != null && !bloc.isClosed) {
      if (epoch != null && bloc.state.presentationEpoch == epoch) {
        bloc.add(const FeedbackToastEvent.presentationFinished());
      } else if (bloc.state.currentMessage != null || bloc.state.pending.isNotEmpty) {
        bloc.add(const FeedbackToastEvent.reset());
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FeedbackToastBloc, FeedbackToastState>(
      listenWhen: (previous, current) =>
          previous.presentationEpoch != current.presentationEpoch && current.currentMessage != null,
      listener: (context, state) {
        unawaited(_playPresentation(context, epoch: state.presentationEpoch));
      },
      child: Stack(
        children: [
          widget.child,
          BlocBuilder<FeedbackToastBloc, FeedbackToastState>(
            buildWhen: (previous, current) => previous.currentMessage != current.currentMessage,
            builder: (context, state) {
              final message = state.currentMessage;
              if (message == null) return const SizedBox.shrink();

              return BlocSelector<AppLayoutBloc, AppLayoutState, AppVersionEnum>(
                selector: (s) => s.appVersion,
                builder: (context, appVersion) {
                  final isMobile = appVersion == AppVersionEnum.mobile;
                  final top = MediaQuery.paddingOf(context).top + (isMobile ? 10 : 16);

                  return Positioned(
                    top: top,
                    left: isMobile ? 16 : 24,
                    right: isMobile ? 16 : 24,
                    child: IgnorePointer(
                      child: SlideTransition(
                        position: _slide,
                        child: FadeTransition(
                          opacity: _fade,
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: isMobile ? 420 : 520),
                              child: Material(
                                color: Colors.transparent,
                                child: Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: isMobile ? 14 : 16,
                                    vertical: isMobile ? 10 : 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: context.color.green,
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.28),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      HugeIcon(
                                        icon: HugeIcons.strokeRoundedCheckmarkCircle02,
                                        size: isMobile ? 18 : 20,
                                        color: context.color.drawerBackground,
                                        strokeWidth: 1.9,
                                      ),
                                      SizedBox(width: isMobile ? 8 : 10),
                                      Expanded(
                                        child: Text(
                                          message,
                                          style: context.styles.bodyLabel.copyWith(
                                            color: context.color.drawerBackground,
                                            fontWeight: FontWeight.w600,
                                            height: 1,
                                            fontSize: isMobile ? 12 : 13,
                                            leadingDistribution: TextLeadingDistribution.even,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
