import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_laboratory/core/enums/main_music_theme.dart';
import 'package:idle_laboratory/features/home/data/repositories/settings_repository.dart';
import 'package:idle_laboratory/features/home/domain/models/audio_settings.dart';
import 'package:idle_laboratory/features/home/domain/ports/app_exit_port.dart';
import 'package:idle_laboratory/features/home/domain/ports/audio_playback_port.dart';
import 'package:idle_laboratory/features/home/domain/services/app_lifecycle_service.dart';
import 'package:idle_laboratory/features/home/domain/services/audio_service.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/settings/settings_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository {}

class _MockAppLifecycleService extends Mock implements AppLifecycleService {}

class _MockAppExitPort extends Mock implements AppExitPort {}

class _FakeAudioPlaybackPort implements AudioPlaybackPort {
  String? loopPath;
  String? cuePath;
  double loopVolume = 1;
  double cueVolume = 1;

  @override
  Future<void> playLoop(String assetPath, {required double volume}) async {
    loopPath = assetPath;
    loopVolume = volume;
  }

  @override
  Future<void> playCue(String assetPath, {required double volume, required bool loop}) async {
    cuePath = assetPath;
    cueVolume = volume;
  }

  @override
  Future<void> stopLoop() async => loopPath = null;

  @override
  Future<void> stopCue() async => cuePath = null;

  @override
  Future<void> setLoopVolume(double volume) async => loopVolume = volume;

  @override
  Future<void> setCueVolume(double volume) async => cueVolume = volume;

  @override
  Future<void> pauseAll() async {}

  @override
  Future<void> resumeAll() async {}

  @override
  Future<void> dispose() async {}
}

void main() {
  late _MockSettingsRepository repository;
  late _FakeAudioPlaybackPort playback;
  late _MockAppLifecycleService lifecycle;
  late _MockAppExitPort appExit;
  late AudioService audioService;
  late SettingsBloc bloc;

  setUpAll(() {
    registerFallbackValue(AudioSettings.defaults());
  });

  setUp(() {
    repository = _MockSettingsRepository();
    playback = _FakeAudioPlaybackPort();
    lifecycle = _MockAppLifecycleService();
    appExit = _MockAppExitPort();
    audioService = AudioService(playback);
    when(() => repository.getUseScientificNotation()).thenAnswer((_) async => false);
    when(() => repository.getAudioSettings()).thenAnswer((_) async => AudioSettings.defaults());
    when(
      () => repository.saveUseScientificNotation(useScientific: any(named: 'useScientific')),
    ).thenAnswer((_) async {});
    when(() => repository.saveAudioSettings(any())).thenAnswer((_) async {});
    when(() => lifecycle.prepareForExit()).thenAnswer((_) async {});
    when(() => appExit.exitApp()).thenAnswer((_) async {});
  });

  tearDown(() async {
    await bloc.close();
  });

  SettingsBloc buildBloc() => SettingsBloc(repository, audioService, lifecycle, appExit);

  test('loads audio volumes and starts focus ambient by default', () async {
    when(
      () => repository.getAudioSettings(),
    ).thenAnswer((_) async => const AudioSettings(musicVolume: 0.2, sfxVolume: 0.3, voiceVolume: 0.4));
    bloc = buildBloc();
    await pumpEventQueue();

    expect(bloc.state.musicVolume, 0.2);
    expect(bloc.state.sfxVolume, 0.3);
    expect(bloc.state.voiceVolume, 0.4);
    expect(bloc.state.mainMusicTheme, MainMusicTheme.focus);
    expect(audioService.musicVolume, 0.2);
    expect(playback.loopPath, 'assets/audio/main2.m4a');
    expect(playback.loopVolume, 0.2);
  });

  test('clamps volume changes and debounces persist', () {
    fakeAsync((async) {
      bloc = buildBloc();
      async.flushMicrotasks();

      bloc.add(const SettingsEvent.musicVolumeChanged(2));
      async.flushMicrotasks();
      expect(bloc.state.musicVolume, 1.0);
      expect(audioService.musicVolume, 1.0);
      verifyNever(() => repository.saveAudioSettings(any()));

      async
        ..elapse(const Duration(milliseconds: 200))
        ..flushMicrotasks();
      verify(
        () => repository.saveAudioSettings(
          any(that: isA<AudioSettings>().having((s) => s.musicVolume, 'musicVolume', 1.0)),
        ),
      ).called(1);
    });
  });

  test('disabling music stops playback', () {
    fakeAsync((async) {
      bloc = buildBloc();
      async.flushMicrotasks();
      expect(playback.loopPath, isNotNull);

      bloc.add(const SettingsEvent.musicEnabledChanged(enabled: false));
      async.flushMicrotasks();

      expect(bloc.state.musicEnabled, isFalse);
      expect(playback.loopPath, isNull);
      expect(playback.loopVolume, 0);
    });
  });

  test('first toggle after hydrate keeps loaded volume (no default wipe)', () async {
    when(() => repository.getAudioSettings()).thenAnswer((_) async => const AudioSettings(musicVolume: 0.5));
    bloc = buildBloc()
      // Queue toggle immediately; started must finish first in the event queue.
      ..add(const SettingsEvent.musicEnabledChanged(enabled: false));
    await pumpEventQueue();

    expect(bloc.state.musicVolume, 0.5);
    expect(bloc.state.musicEnabled, isFalse);
  });

  test('switches main music theme to chill and persists', () {
    fakeAsync((async) {
      bloc = buildBloc();
      async.flushMicrotasks();

      bloc.add(const SettingsEvent.mainMusicThemeChanged(MainMusicTheme.chill));
      async.flushMicrotasks();

      expect(bloc.state.mainMusicTheme, MainMusicTheme.chill);
      expect(playback.loopPath, 'assets/audio/main1.m4a');

      async
        ..elapse(const Duration(milliseconds: 200))
        ..flushMicrotasks();
      verify(
        () => repository.saveAudioSettings(
          any(that: isA<AudioSettings>().having((s) => s.mainMusicTheme, 'mainMusicTheme', MainMusicTheme.chill)),
        ),
      ).called(1);
    });
  });

  test('exitConfirmed flushes lifecycle then exits', () async {
    bloc = buildBloc();
    await pumpEventQueue();

    bloc.add(const SettingsEvent.exitConfirmed());
    await pumpEventQueue();

    verify(() => lifecycle.prepareForExit()).called(1);
    verify(() => appExit.exitApp()).called(1);
  });
}
