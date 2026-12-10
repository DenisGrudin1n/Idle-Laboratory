import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_laboratory/core/bloc/app_layout/app_layout_bloc.dart';
import 'package:idle_laboratory/core/constants/achievements_catalog.dart';
import 'package:idle_laboratory/core/enums/app_version_enum.dart';
import 'package:idle_laboratory/core/theme/app_theme.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/achievements/achievements_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/achievements/achievement_tile.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/achievements/achievements_content.dart';
import 'package:idle_laboratory/l10n/app_localizations.dart';
import 'package:mocktail/mocktail.dart';

class _MockAppLayoutBloc extends Mock implements AppLayoutBloc {}

class _MockAchievementsBloc extends Mock implements AchievementsBloc {}

void main() {
  late _MockAppLayoutBloc layoutBloc;
  late _MockAchievementsBloc achievementsBloc;

  setUp(() {
    layoutBloc = _MockAppLayoutBloc();
    achievementsBloc = _MockAchievementsBloc();

    when(() => layoutBloc.state).thenReturn(const AppLayoutState.initial(appVersion: AppVersionEnum.mobile));
    when(() => layoutBloc.stream).thenAnswer((_) => const Stream.empty());

    final items = AchievementsCatalog.all
        .take(3)
        .map((definition) => AchievementListItem(definition: definition, tierProgress: 0))
        .toList(growable: false);
    when(() => achievementsBloc.state).thenReturn(AchievementsState(items: items));
    when(() => achievementsBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => achievementsBloc.add(any())).thenReturn(null);
  });

  setUpAll(() {
    registerFallbackValue(const AchievementsEvent.setWatching(watching: false));
  });

  testWidgets('AchievementsContent renders header and tiles', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: MultiBlocProvider(
          providers: [
            BlocProvider<AppLayoutBloc>.value(value: layoutBloc),
            BlocProvider<AchievementsBloc>.value(value: achievementsBloc),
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
            home: const Scaffold(body: AchievementsContent()),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Achievements'), findsOneWidget);
    expect(find.textContaining('unlocked'), findsOneWidget);
    expect(find.byType(AchievementTile), findsWidgets);
    verify(() => achievementsBloc.add(const AchievementsEvent.setWatching(watching: true))).called(1);
    expect(tester.takeException(), isNull);
  });
}
