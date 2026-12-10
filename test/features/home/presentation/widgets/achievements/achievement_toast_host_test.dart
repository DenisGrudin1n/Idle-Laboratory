import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_laboratory/core/bloc/app_layout/app_layout_bloc.dart';
import 'package:idle_laboratory/core/enums/achievement_id.dart';
import 'package:idle_laboratory/core/enums/app_version_enum.dart';
import 'package:idle_laboratory/core/theme/app_theme.dart';
import 'package:idle_laboratory/features/home/domain/models/achievement_toast_event.dart';
import 'package:idle_laboratory/features/home/domain/models/achievements_progress_model/achievements_progress_model.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/achievements/achievements_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/achievements/toast_queue/achievement_toast_queue_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/achievements/achievement_toast.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/achievements/achievement_toast_host.dart';
import 'package:idle_laboratory/l10n/app_localizations.dart';
import 'package:mocktail/mocktail.dart';

class _MockAppLayoutBloc extends Mock implements AppLayoutBloc {}

class _FakeAchievementsBloc extends Fake implements AchievementsBloc {
  _FakeAchievementsBloc(this._state) : _controller = StreamController<AchievementsState>.broadcast();

  AchievementsState _state;
  final StreamController<AchievementsState> _controller;

  @override
  AchievementsState get state => _state;

  @override
  Stream<AchievementsState> get stream => _controller.stream;

  void emitToast(AchievementToastEvent toast) {
    _state = AchievementsState.fromProgress(
      AchievementsProgressModel.initial(),
      latestToast: toast,
      toastNonce: _state.toastNonce + 1,
    );
    _controller.add(_state);
  }

  Future<void> disposeController() => _controller.close();
}

void main() {
  late _MockAppLayoutBloc layoutBloc;
  late _FakeAchievementsBloc achievementsBloc;

  setUp(() {
    layoutBloc = _MockAppLayoutBloc();
    achievementsBloc = _FakeAchievementsBloc(
      AchievementsState.fromProgress(AchievementsProgressModel.initial()),
    );
    when(() => layoutBloc.state).thenReturn(const AppLayoutState.initial(appVersion: AppVersionEnum.mobile));
    when(() => layoutBloc.stream).thenAnswer((_) => const Stream.empty());
  });

  tearDown(() async {
    await achievementsBloc.disposeController();
  });

  testWidgets('AchievementToastHost shows toast card from AchievementsBloc', (tester) async {
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AppLayoutBloc>.value(value: layoutBloc),
          BlocProvider<AchievementsBloc>.value(value: achievementsBloc),
          BlocProvider(create: (_) => AchievementToastQueueBloc()),
        ],
        child: MaterialApp(
          theme: AppTheme.defaultTheme,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en')],
          home: const AchievementToastHost(child: SizedBox.expand()),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(AchievementToastCard), findsNothing);

    achievementsBloc.emitToast(
      const AchievementToastEvent(
        id: AchievementId.debugToastProbe,
        kind: AchievementToastKind.unlocked,
        tierProgress: 1,
        tierCount: 1,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(AchievementToastCard), findsOneWidget);
    expect(find.text('Achievement Unlocked'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
