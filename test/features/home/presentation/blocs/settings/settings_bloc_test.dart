import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idle_laboratory/features/home/data/repositories/settings_repository.dart';
import 'package:idle_laboratory/features/home/domain/models/audio_settings.dart';
import 'package:idle_laboratory/features/home/domain/services/audio_service.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/settings/settings_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  late _MockSettingsRepository repository;
  late AudioService audioService;
  late SettingsBloc bloc;

  setUpAll(() {
    registerFallbackValue(AudioSettings.defaults());
  });

  setUp(() {
    repository = _MockSettingsRepository();
    audioService = AudioService();
    when(() => repository.getUseScientificNotation()).thenAnswer((_) async => false);
    when(() => repository.getAudioSettings()).thenAnswer((_) async => AudioSettings.defaults());
    when(
      () => repository.saveUseScientificNotation(useScientific: any(named: 'useScientific')),
    ).thenAnswer((_) async {});
    when(() => repository.saveAudioSettings(any())).thenAnswer((_) async {});
  });

  tearDown(() async {
    await bloc.close();
  });

  test('loads audio volumes and applies them to AudioService', () async {
    when(
      () => repository.getAudioSettings(),
    ).thenAnswer((_) async => const AudioSettings(musicVolume: 0.2, sfxVolume: 0.3, voiceVolume: 0.4));
    bloc = SettingsBloc(repository, audioService);
    await pumpEventQueue();

    expect(bloc.state.musicVolume, 0.2);
    expect(bloc.state.sfxVolume, 0.3);
    expect(bloc.state.voiceVolume, 0.4);
    expect(audioService.musicVolume, 0.2);
    expect(audioService.sfxVolume, 0.3);
    expect(audioService.voiceVolume, 0.4);
  });

  test('clamps volume changes and debounces persist', () {
    fakeAsync((async) {
      bloc = SettingsBloc(repository, audioService);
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
}
