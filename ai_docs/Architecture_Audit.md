# Architecture Audit (whole codebase)

Phased review using `./review_codebase.sh <PHASE>` (same rules as `review_pr.sh`, but for `lib/` slices).

Branch: `code-refactoring`  
Started: 2026-10-11

## How to run

```bash
./review_codebase.sh --list
./review_codebase.sh 1-bootstrap   # paste into Cursor Agent
# …then 2-core, 3-data, …
```

Each Agent run must append findings below and tick the phase when finished.

## Checklist

- [x] `1-bootstrap` — main.dart + `lib/app/` _(2026-10-11)_
- [x] `2-core` — `lib/core/` _(2026-10-11)_
- [x] `3-data` — repositories + `LocalStorageDataSource` _(2026-12-08)_
- [x] `4-domain` — domain models + services _(2026-12-08)_
- [x] `5-blocs` — presentation BLoCs / Cubits _(2026-12-08)_
- [x] `6-ui-cells` — cells / production / energy / prestige UI + `CellsScreen` _(2026-12-08)_
- [x] `7-ui-crafting` — crafting / research / storage UI _(2026-12-08)_
- [x] `8-ui-meta` — statistics / story / settings / misc chrome _(2026-12-08)_

## Coverage

**Reviewed:** `1-bootstrap`, `2-core`, `3-data`, `4-domain`, `5-blocs`, `6-ui-cells`, `7-ui-crafting`, `8-ui-meta`  
**Left:** none (phased audit complete)

## Findings

### Phase 1-bootstrap — Bootstrap (main + AppWidget)

#### Critical Architectural Breaches

- None.

#### Refactoring Options

- ~~`lib/main.dart`: silent `getIt<AppLifecycleService>()`~~ **Fixed** — `registerAppLifecycleObserver()` makes bootstrap intent explicit; home route wired via `AppRouter.configure` from `main`.
- ~~`EnergyBloc` / `CellsBloc` / `PrestigeBloc` `.start()` at root~~ **Documented** in `AppWidget` (always-on chrome vs tab-scoped inert blocs). Re-confirm stream scope in phases `5-blocs` / `6-ui-cells` if needed.
- `lib/app/app_widget.dart`: root `MultiBlocProvider` lists every game BLoC for the single home feature. Fine today; if more features appear, consider shell vs route/tab-scoped providers so unused domains are not constructed for the whole process lifetime.

#### Notes

- Slice is only `main.dart` + `AppWidget`: DI via GetIt, no SharedPreferences/repos in UI, landscape lock + l10n + `AppLayoutBloc` text scale + `CellLoopAnimationScope` all align with documented patterns. Deeper stream/timer/lifecycle behaviour belongs in later phases.

### Phase 2-core — Core (lib/core)

#### Critical Architectural Breaches

- ~~**Core widgets → feature presentation**~~ **Fixed** — `AppLayoutBloc` lives in `lib/core/bloc/app_layout/`; core widgets import that path. `TopNavigationBar` takes optional `sectionKey` (tutorial key supplied by feature callers).

- ~~**`enums/` not enum-only**~~ **Fixed** — display/`IconData` moved to `extensions/*_l10n_ext.dart` / `main_navigation_tab_ext.dart`; removed unused `Localized` interface.

- **Core helpers may import home models (documented).** Project rule: do **not** put `constants/` / `extensions/` / `utils/` under `lib/features/*/`. Keep them in `lib/core/` (e.g. `cell_model_ext`, `cell_level_constants`, `validators` with `GameErrors` codes). Single-feature tradeoff until a multi-feature split moves models or splits helpers.

#### Refactoring Options

- ~~`AppRouter` hard-wires `CellsScreen`~~ **Fixed** — `AppRouter.configure(homeBuilder: …)` from `main.dart`.
- ~~`GameValidators` English strings~~ **Fixed** — `GameErrors` codes only.
- Folded `CellEnergyPerSecond` into `GameBalance` calls on `CellModelExt`.
- Debug overlay `RebuildProfilerOverlay` uses a widget `Timer` — fine under `lib/core/debug/`; do not copy that pattern for game meta stats.

#### Notes

- Compliant / keep: `StorageKeys`, `PersistenceLabels`, `guardAsync` / `fireAndForget`, converters, `GameBalance`, `SafeBloc` (+ `AppLayoutBloc` now extends it), `CellLoopAnimationScope`, breakpoints via `GameConstants` + `AppLayoutRepository`.
- DI config (`get_it_service_locator.config.dart`) still imports feature services/blocs — expected for injectable registration, not a widget/domain layering break.

### Phase 3-data — Data layer (repositories + LocalStorageDataSource)

#### Critical Architectural Breaches

- ~~**`CellRepositoryImpl` embeds game rules / catalog seeding.**~~ **Fixed** — `DefaultCells` in `lib/core/constants/`; repo is load/save/clear only; `CellsService` owns defaults.

- ~~**Empty `catch` swallows persistence decode failures**~~ **Fixed** — corrupt cell/production entries log + skip via `developer.log`.

#### Refactoring Options

- ~~**Duplicate BigNumber prefs encoding**~~ **Fixed** — shared `BigNumberPrefsCodec`.
- ~~`getDefaultCells` on the repository interface~~ **Fixed** — removed from `CellRepository`.
- ~~`StorageKeys.lastSaveTime`~~ **Confirmed dead** — key already absent from `StorageKeys` (no callers).
- Interface style inconsistency (`abstract class` vs `abstract interface class` on `StorageRepository`) is harmless; unify when touching those files.

#### Notes

- Slice otherwise matches the documented stack: `LocalStorageDataSource` is a thin SharedPreferences façade; repos use `StorageKeys` + `guardAsync`; Freezed `fromJson`/`toJson` for cells/production/statistics/inventory; injectable `@LazySingleton(as: …)`; no Firebase/remote clients; story lore sync reads are intentional and key-mapped via `StorageKeys`. Prestige-reset / lifetime-vs-run clear semantics covered in phase `4-domain`.

### Phase 4-domain — Domain (models + services)

#### Critical Architectural Breaches

- None remaining after refactors in this pass.

#### Refactoring Options (applied)

- ~~Energy / storage load futures without failure logging~~ **Fixed** — `developer.log` + keep seed (mirrors prestige/statistics).
- ~~`CellsService.dispose` cancelled timers without flush~~ **Fixed** — `fireAndForget(saveCells/saveProduction)` on dispose; new `PersistenceLabels.cellsDispose` / `productionDispose`.
- ~~`StorageService.saveInventory` only flushed pending debounce~~ **Fixed** — explicit flush always writes `_inventorySubject.value`.
- ~~`StorageService` unseeded `BehaviorSubject`~~ **Fixed** — seeded with `StorageInventoryModel.empty()`.
- ~~`CellsService` imported `package:flutter/foundation.dart` for `listEquals`~~ **Fixed** — local `_sameCells` equality helper.
- ~~Craft batch max lived in `CraftingBloc`~~ **Fixed** — `CraftingService.normalizeQuantity` + `start` uses it.
- ~~Hot production tick never debounced-autosaved~~ **Fixed** — `_tickProduction` calls `_saveProductionThrottled`.
- ~~Cold cells load aborting `_init` wiring~~ **Fixed** — try/catch + defaults, then always wire listeners/timer.
- ~~`PrestigeService.dispose` without flush~~ **Fixed** — `fireAndForget(saveState(), PersistenceLabels.prestigeDispose)`.
- ~~Prestige mid-reset kill window~~ **Fixed** — `registerRunResetHandler` + awaited energy/cells reset; prestige + statistics saves after `_resetRun`.
- ~~`AppLifecycleService` Flutter binding in domain~~ **Fixed** — Flutter-free service; `lib/app/app_lifecycle_observer.dart` bridges `WidgetsBindingObserver`.
- ~~Dead `StorageService.reset`~~ **Removed**.

#### Notes

- Services own timers, `BehaviorSubject`s, game rules, `@lazySingleton`; persistence only via repositories.
- Prestige `runReset$` still notifies crafting; cells reset awaits via registered handler. Inventory / lore / lifetime stats survive.
- `AppLifecycleService` flush + playtime rules match architecture.mdc.
- `DefaultCells`, prestige load logging, statistics clock `@ignoreParam` confirmed in place.

### Phase 5-blocs — Presentation BLoCs

#### Critical Architectural Breaches

- ~~Story production-max lore depended on hot-gated `productionByCellId`~~ **Fixed** — always-on distinct `darkMatterAccelerationLevel` on `CellsBloc` for `CellsScreen` lore.
- ~~Craft quantity clamp in BLoC~~ **Fixed** — delegated to `CraftingService.normalizeQuantity`.
- ~~`PrestigeBloc` always-on hot multiplier mirror~~ **Fixed** — `PrestigeEvent.setWatching` from `CellContent` + `throttleTime`.
- ~~Story game rules in `CellsScreen` listeners~~ **Fixed** — milestones/ending detected in `StoryLoreService`; screen only plays pending UI.

#### Refactoring Options (applied)

- ~~`EnergyBloc` unthrottled header streams~~ **Fixed** — `throttleTime(GameBalance.streamDistinctThrottle)`.
- ~~`StatisticsBloc` prestige mirror unthrottled while watching~~ **Fixed** — same live-value throttle as energy/eps.
- ~~Dead `EnergyEvent.updateEPS`~~ **Fixed** — removed; EPS owned by `CellsService` → `EnergyService`.
- ~~Crafting picker stale production while cells tab unmounted~~ **Fixed** — `CellsEvent.syncProductionSnapshot` before cell picker dialog.
- ~~Duplicate `totalEnergy` mirror on `CellsBloc`~~ **Fixed** — removed; prestige UI reads `EnergyBloc`.

#### Notes

- `CellsBloc` / `StatisticsBloc` / `CraftingBloc` / `PrestigeBloc` use `setWatching`; stream→`add` BLoCs extend `SafeBloc`.
- Always-on by design: `EnergyBloc` (header), `StorageBloc` (badge/story), navigation/settings.
- Catalog `cells$` always-on for unlock lore — intentional.

### Phase 6-ui-cells — cells / production / energy / prestige UI

#### Critical Architectural Breaches

- None remaining. `CellContent` owns `CellsEvent.setWatching` + `PrestigeEvent.setWatching` for cells/production tabs (do **not** nest a second watch on `ProductionContent` — boolean gate is not refcounted).

#### Refactoring Options (applied)

- ~~Production grid fixed `crossAxisCount: 4`~~ **Fixed** — `AppLayoutBloc` → 2/3/4 by breakpoint.
- ~~Production tiles rebuild as one map~~ **Fixed** — per-cell `BlocSelector` on `CellProductionEntry`; `appVersion` hoisted.
- ~~Prestige reset raw `AlertDialog`~~ **Fixed** — `AppDialog` + `ActionButton`.
- ~~EPS fallback `'0.0'`~~ **Fixed** — `BigNumber.zero().format(compact: true)`.
- Story production-max listener now uses `darkMatterAccelerationLevel` (phase 5).

#### Notes

- `BlocSelector` usage is the norm; prestige chrome + nav sizing use `MediaQuery` for geometry (OK).
- Story milestones detected in `StoryLoreService` (cells/production/inventory streams); `CellsScreen` only plays pending beat/ending UI.

### Phase 7-ui-crafting — crafting / research / storage UI

#### Critical Architectural Breaches

- None remaining after picker / storage grid fixes.

#### Refactoring Options (applied)

- ~~Storage inventory grid fixed 6 columns~~ **Fixed** — `AppLayoutBloc` 3/4/6.
- ~~Cell / material picker grids fixed columns~~ **Fixed** — responsive via `AppLayoutBloc`.
- ~~Storage tile hardcoded `'0'`~~ **Fixed** — always `craftingQuantityMultiplier(count)`.
- ~~Fat crafting `BlocBuilder` / nested LayoutBuilders~~ **Fixed** — `BlocSelector` (progress zeroed) + single `LayoutBuilder`.

#### Notes

- `CraftingInterfacePanel` `setWatching` mount/dispose correct; progress bar isolated.
- Research / storage use `SectionCard` + l10n.

### Phase 8-ui-meta — statistics / story / settings

#### Critical Architectural Breaches

- None.

#### Refactoring Options (applied)

- ~~Settings chrome without `SectionCard` / layout awareness~~ **Fixed** — `AppLayoutBloc` + `SectionCard` for scientific toggle; debug actions in one card.
- ~~Story dialog `barrierLabel` hardcodes~~ **Fixed** — l10n keys `prologueDialogBarrierLabel`, `storyLoreDialogBarrierLabel`, `endingRevealDialogBarrierLabel`.
- ~~Statistics energy live+lifetime one selector~~ **Fixed** — split lifetime vs current energy/EPS selectors.
- ~~Tutorial skip `Colors.white`~~ **Fixed** — `context.color.titleText`.

#### Notes

- Statistics gates hot streams with `setWatching`; playtime stays in `StatisticsService`.
- Story overlays use animation controllers for cinematic timing only (not game meta timers).
