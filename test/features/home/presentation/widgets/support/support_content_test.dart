import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_laboratory/core/bloc/app_layout/app_layout_bloc.dart';
import 'package:idle_laboratory/core/enums/app_version_enum.dart';
import 'package:idle_laboratory/core/theme/app_theme.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/support/support_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/support/support_link_launcher.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/support/support_content.dart';
import 'package:idle_laboratory/l10n/app_localizations.dart';
import 'package:mocktail/mocktail.dart';

class _MockAppLayoutBloc extends Mock implements AppLayoutBloc {}

class _FakeSupportLinkLauncher extends SupportLinkLauncher {
  int openKoFiCalls = 0;

  @override
  Future<bool> openKoFi() async {
    openKoFiCalls++;
    return true;
  }
}

void main() {
  late _MockAppLayoutBloc layoutBloc;
  late _FakeSupportLinkLauncher launcher;

  setUp(() {
    layoutBloc = _MockAppLayoutBloc();
    launcher = _FakeSupportLinkLauncher();
    when(() => layoutBloc.state).thenReturn(const AppLayoutState.initial(appVersion: AppVersionEnum.mobile));
    when(() => layoutBloc.stream).thenAnswer((_) => const Stream.empty());
  });

  testWidgets('SupportContent renders copy and opens Ko-fi on tap', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: MultiBlocProvider(
          providers: [
            BlocProvider<AppLayoutBloc>.value(value: layoutBloc),
            BlocProvider(create: (_) => SupportBloc(launcher)),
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
            home: const Scaffold(body: SupportContent()),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Support the Lab'), findsOneWidget);
    expect(find.text('Tip on Ko-fi'), findsOneWidget);

    await tester.tap(find.text('Tip on Ko-fi'));
    await tester.pump();
    await tester.pump();

    expect(launcher.openKoFiCalls, 1);
    expect(tester.takeException(), isNull);
  });
}
