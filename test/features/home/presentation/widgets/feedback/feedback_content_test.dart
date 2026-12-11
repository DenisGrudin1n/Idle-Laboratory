import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_laboratory/core/bloc/app_layout/app_layout_bloc.dart';
import 'package:idle_laboratory/core/enums/app_version_enum.dart';
import 'package:idle_laboratory/core/theme/app_theme.dart';
import 'package:idle_laboratory/features/home/domain/ports/feedback_device_info_port.dart';
import 'package:idle_laboratory/features/home/domain/ports/feedback_endpoint_port.dart';
import 'package:idle_laboratory/features/home/domain/ports/feedback_image_pick_port.dart';
import 'package:idle_laboratory/features/home/domain/ports/feedback_screenshot_upload_port.dart';
import 'package:idle_laboratory/features/home/domain/ports/feedback_submit_port.dart';
import 'package:idle_laboratory/features/home/domain/services/feedback_service.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/feedback/feedback_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/feedback/toast/feedback_toast_bloc.dart';
import 'package:idle_laboratory/features/home/presentation/widgets/feedback/feedback_content.dart';
import 'package:idle_laboratory/l10n/app_localizations.dart';
import 'package:mocktail/mocktail.dart';

class _MockAppLayoutBloc extends Mock implements AppLayoutBloc {}

class _MockSubmitPort extends Mock implements FeedbackSubmitPort {}

class _MockDeviceInfo extends Mock implements FeedbackDeviceInfoPort {}

class _MockUploader extends Mock implements FeedbackScreenshotUploadPort {}

class _FakeImagePickPort extends Fake implements FeedbackImagePickPort {
  @override
  Future<FeedbackImagePickResult> pickFromGallery() async =>
      const FeedbackImagePickCancelled();
}

class _FakeEndpointPort extends Fake implements FeedbackEndpointPort {
  @override
  bool get isConfigured => true;

  @override
  String get submitUrl => 'https://example.test/form';

  @override
  String get screenshotUploadUrl => 'https://example.test/upload';

  @override
  String get screenshotRetention => '72h';
}

void main() {
  late _MockAppLayoutBloc layoutBloc;
  late FeedbackBloc feedbackBloc;
  late FeedbackToastBloc toastBloc;
  late FeedbackImagePickPort imagePicker;

  setUp(() {
    layoutBloc = _MockAppLayoutBloc();
    toastBloc = FeedbackToastBloc();
    imagePicker = _FakeImagePickPort();
    feedbackBloc = FeedbackBloc(
      FeedbackService(
        _MockSubmitPort(),
        _MockDeviceInfo(),
        _FakeEndpointPort(),
        _MockUploader(),
      ),
    );
    when(() => layoutBloc.state).thenReturn(const AppLayoutState.initial(appVersion: AppVersionEnum.mobile));
    when(() => layoutBloc.stream).thenAnswer((_) => const Stream.empty());
  });

  tearDown(() async {
    await feedbackBloc.close();
    await toastBloc.close();
  });

  Widget wrap(Widget child) {
    return MediaQuery(
      data: const MediaQueryData(size: Size(390, 844)),
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AppLayoutBloc>.value(value: layoutBloc),
          BlocProvider.value(value: feedbackBloc),
          BlocProvider.value(value: toastBloc),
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
          home: Scaffold(body: child),
        ),
      ),
    );
  }

  testWidgets('FeedbackContent renders form chrome', (tester) async {
    await tester.pumpWidget(wrap(FeedbackContent(imagePicker: imagePicker)));
    await tester.pump();

    expect(find.text('Send beta feedback'), findsOneWidget);
    expect(find.text('Send feedback'), findsOneWidget);
    expect(find.text('Bug'), findsOneWidget);
    expect(feedbackBloc.state.canSubmit, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FeedbackContent accepts typed message input', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(1280, 800)),
        child: MultiBlocProvider(
          providers: [
            BlocProvider<AppLayoutBloc>.value(value: layoutBloc),
            BlocProvider.value(value: feedbackBloc),
            BlocProvider.value(value: toastBloc),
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
            home: Scaffold(body: FeedbackContent(imagePicker: imagePicker)),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.enterText(find.byKey(const ValueKey('feedback_message_field')), 'Test');
    await tester.pump();

    expect(find.text('Test'), findsOneWidget);
    expect(feedbackBloc.state.message, 'Test');
    expect(feedbackBloc.state.canSubmit, isTrue);
    expect(tester.takeException(), isNull);
  });
}
