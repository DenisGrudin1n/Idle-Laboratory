import 'package:flutter_test/flutter_test.dart';
import 'package:idle_laboratory/core/enums/achievement_id.dart';
import 'package:idle_laboratory/core/enums/main_navigation_tab.dart';
import 'package:idle_laboratory/features/home/domain/models/achievement_toast_event.dart';
import 'package:idle_laboratory/features/home/domain/models/achievements_progress_model/achievements_progress_model.dart';
import 'package:idle_laboratory/features/home/domain/services/achievements_service.dart';
import 'package:idle_laboratory/features/home/presentation/blocs/achievements/achievements_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';

class _MockAchievementsService extends Mock implements AchievementsService {}

void main() {
  late _MockAchievementsService service;
  late BehaviorSubject<AchievementsProgressModel> progressSubject;
  late PublishSubject<AchievementToastEvent> toastSubject;

  setUpAll(() {
    registerFallbackValue(MainNavigationTab.cells);
  });

  setUp(() {
    service = _MockAchievementsService();
    progressSubject = BehaviorSubject.seeded(AchievementsProgressModel.initial());
    toastSubject = PublishSubject<AchievementToastEvent>();

    when(() => service.ready).thenAnswer((_) async {});
    when(() => service.current).thenAnswer((_) => progressSubject.value);
    when(() => service.progress$).thenAnswer((_) => progressSubject.stream);
    when(() => service.toast$).thenAnswer((_) => toastSubject.stream);
    when(() => service.notifyMainTabVisited(any())).thenReturn(null);
    when(() => service.notifyStatisticsScrolledToEnd()).thenReturn(null);
    when(() => service.notifyTutorialCompleted()).thenReturn(null);
    when(() => service.notifyTutorialReplayed()).thenReturn(null);
    when(() => service.notifyScientificNotationEnabled()).thenReturn(null);
    when(() => service.notifyBloodstoneDetailOpened()).thenReturn(null);
    when(() => service.notifyEndingSequenceCompleted()).thenReturn(null);
    when(() => service.debugTriggerTestAchievement()).thenReturn(null);
  });

  tearDown(() async {
    await progressSubject.close();
    await toastSubject.close();
  });

  AchievementsBloc buildBloc() => AchievementsBloc(service);

  test('toast stream bumps latestToast and toastNonce without requiring setWatching', () async {
    final bloc = buildBloc();
    await Future<void>.delayed(Duration.zero);

    const toast = AchievementToastEvent(
      id: AchievementId.debugToastProbe,
      kind: AchievementToastKind.unlocked,
      tierProgress: 1,
      tierCount: 1,
    );
    toastSubject.add(toast);
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.latestToast, same(toast));
    expect(bloc.state.toastNonce, 1);

    toastSubject.add(toast);
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.toastNonce, 2);

    await bloc.close();
  });

  test('setWatching syncs items from progress stream; stop cancels list updates', () async {
    final unlocked = AchievementsProgressModel.initial().copyWith(
      entries: {
        AchievementId.debugToastProbe.name: AchievementEntryModel(
          unlockedAtEpochMs: DateTime.utc(2026).millisecondsSinceEpoch,
          tierProgress: 1,
        ),
      },
    );
    progressSubject.add(unlocked);

    final bloc = buildBloc();
    await Future<void>.delayed(Duration.zero);

    expect(
      bloc.state.items.any((item) => item.definition.id == AchievementId.debugToastProbe && item.isUnlocked),
      isFalse,
    );

    bloc.add(const AchievementsEvent.setWatching(watching: true));
    await Future<void>.delayed(Duration.zero);

    expect(
      bloc.state.items.any((item) => item.definition.id == AchievementId.debugToastProbe && item.isUnlocked),
      isTrue,
    );

    final afterWatch = AchievementsProgressModel.initial().copyWith(tutorialCompleted: true);
    progressSubject.add(afterWatch);
    await Future<void>.delayed(Duration.zero);
    // Progress emit while watching rebuilds items (catalog still same length).
    expect(bloc.state.items.length, greaterThan(0));

    bloc.add(const AchievementsEvent.setWatching(watching: false));
    await Future<void>.delayed(Duration.zero);

    final ignored = AchievementsProgressModel.initial().copyWith(
      entries: {
        AchievementId.firstDrop.name: AchievementEntryModel(
          unlockedAtEpochMs: DateTime.utc(2026, 2).millisecondsSinceEpoch,
          tierProgress: 1,
        ),
      },
    );
    progressSubject.add(ignored);
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.items.any((item) => item.definition.id == AchievementId.firstDrop && item.isUnlocked), isFalse);

    await bloc.close();
  });

  test('intent events forward to AchievementsService', () async {
    final bloc = buildBloc();
    await Future<void>.delayed(Duration.zero);

    bloc
      ..add(const AchievementsEvent.mainTabVisited(MainNavigationTab.statistics))
      ..add(const AchievementsEvent.statisticsScrolledToEnd())
      ..add(const AchievementsEvent.tutorialCompleted())
      ..add(const AchievementsEvent.tutorialReplayed())
      ..add(const AchievementsEvent.scientificNotationEnabled())
      ..add(const AchievementsEvent.bloodstoneDetailOpened())
      ..add(const AchievementsEvent.endingSequenceCompleted());
    await Future<void>.delayed(Duration.zero);

    verify(() => service.notifyMainTabVisited(MainNavigationTab.statistics)).called(1);
    verify(() => service.notifyStatisticsScrolledToEnd()).called(1);
    verify(() => service.notifyTutorialCompleted()).called(1);
    verify(() => service.notifyTutorialReplayed()).called(1);
    verify(() => service.notifyScientificNotationEnabled()).called(1);
    verify(() => service.notifyBloodstoneDetailOpened()).called(1);
    verify(() => service.notifyEndingSequenceCompleted()).called(1);

    await bloc.close();
  });
}
