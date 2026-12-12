# AI Documentation & Roadmap

This folder contains documentation, prompts, and roadmap details for the AI assistant to follow during the development of **Idle Laboratory**.

---

## ✅ Implemented Features (Completed)

### 1. Energy & Production System
- **EU Generation**: Real-time energy generation based on active cells and production stock.
- **Scientific Notation**: Toggleable display for large numbers to keep the UI clean.
- **Auto-Save**: Periodic persistence of energy and production state.

### 2. Energy Cells System
- **Cell Tiers**: 16 unique energy cells (Basic, Heat, Ice, etc.) with progressive unlock requirements.
- **Leveling**: Cells can be leveled up to increase their base Energy Per Second (EPS).
- **Production**: Automated cell generation with upgradeable acceleration levels.
- **Visuals**: Animated battery-style graphics reflecting the "fill level" and energy activity.

### 3. Crafting & Merging Logic
- **Base Tier Crafting**: Ability to consume energy cells to create Tier 1 research materials.
- **Reagent Merging**: A merge system where two materials can be combined to create a higher-tier material based on the research tree hierarchy.
- **Reaction Process**: Visual progress bar, energy costs, and timed reactions (currently 5s for testing).
- **Auto-Cleanup**: Input and output slots automatically clear upon successful reaction completion.

### 4. Research Tree
- **Binary Hierarchy**: A visual 31-node pyramid representing the path from base materials to the ultimate endgame item.
- **Interactive Nodes**: Tapping any node opens a detailed dialog with material descriptions and crafting requirements.
- **Visual Conduits**: Dynamic lines connecting materials to show merge paths.

### 5. Storage & Inventory
- **Material Grid**: A dedicated tab showing all 31 materials with current stock counts.
- **Persistence**: Full local storage saving for all crafted materials.
- **Badge Notifications**: Animated "+1" popups on the Storage tab when a craft finishes, visible from any sub-tab.

### 6. Prestige System
- **Reset Mechanic**: Ability to reset progress in exchange for a permanent EPS multiplier.
- **Thresholds**: Progressive requirements to trigger the next prestige level.

### 7. Advanced Crafting System (Bulk Crafting)
- **Quantity Input**: A specialized text field to specify exactly how many materials to craft.
- **"Pay-as-you-go" Logic**: Materials and energy are deducted per unit produced, ensuring no resources are lost if a reaction is stopped early.
- **Queue Management**: Real-time decrementing counter showing remaining items in the queue.
- **Manual Stop**: Ability to cancel an ongoing bulk reaction at any time.
- **Reactive Validation**: The interface automatically enables/disables based on real-time resource generation.
- **Enhanced UX**: Dynamic cost updates and smarter sidebar animations that follow the player across different menu sections.

### 8. Tablet/Desktop Layout
- **Remove ScreenUtil**: Transitioned away from `flutter_screenutil` to a more manual, BLoC-driven layout system.
- **Responsive Adjustments**: Used `AppLayoutBloc` to fine-tune UI elements for mobile, tablet, and desktop.
- **Adaptive Components**: Ensured all widgets (buttons, text fields, modals) look natural across all screen sizes.
- **Unified Border System**: Created `AppBorderContainer` and `AppDivider` for consistent responsive styling.

### 9. Onboarding & Tutorial System
- **Tutorial Overlay**: Spotlight via `tutorial_coach_mark`.
- **Lore Integration**: Magician character guides the player through tabs (kind / greedy sprites).
- **Trigger Logic**: Auto-start on first app entry only; tab tutorials on first visit to each tab.
- **Prologue**: Kind-magician intro (2 pages) before coach marks; Bloodstone framed as hope.
- **Manual restart**: Overview → Tutorial Access → Replay Tutorial.
- **Persistence**: Prologue + main/tab tutorials use SharedPreferences (`tutorial_*_seen`), same pattern as mid-game story beats.

### 10. Game Lore & Endgame Story
- **Victory Condition**: Ending triggers when Bloodstone of Dominion is crafted.
- **Prologue**: Kind-magician welcome + Bloodstone-as-hope pitch (before tutorial).
- **Mid-game lore beats** (4 greedy-arc steps):
  1. Dark Matter cell unlocked (Energy Cells tab).
  2. Dark Matter production max acceleration (Production tab, level 100).
  3. First Blood Drop crafted.
  4. Abyssal Heart crafted (darker tone before epilogue).
- **Evil reveal**: Magician (`magician_evil`) confesses true intent after the craft.
- **Epilogue**: "To Be Continued" screen after the reveal.
- **Debug**: Replay buttons in Settings (`kDebugMode`) — remove/comment when polish is done.
- Mid-game beats + ending + onboarding/tutorial first-open flags persist via SharedPreferences.

---

## 🚀 Future Roadmap (TODOs)

### 1. Overview Section Enhancements
- [x] **Game Lore blurb**: Short explanation of the world / player role + persistent “ultimate goal” reminder (Quest: Craft the Bloodstone).
- [x] **Tutorial Access**: Prominent "Replay Tutorial" button.

### 2. Statistics Tab
- [x] **Data Tracking** (Book-o-Stats style; expandable rows for per-type breakdowns):
  - **Time & sessions:** total play time (live adaptive tick + progressive format); sessions started (cold starts); longest continuous session (one process lifetime stretch — continues across inactive/paused/hidden, ends on terminate/dispose); first launch date; days since first launch (derived)
  - **Energy:** lifetime generated; lifetime spent; peak energy; peak EPS; current energy; current EPS; energy earned this prestige run
  - **Cells:** lifetime produced / stock (all + per type expandable); lifetime cell level-ups; total cell levels (snapshot + peak record)
  - **Production:** lifetime production level-ups; total production accel levels (snapshot + peak record)
  - **Crafting & research:** reactions completed; materials crafted (all + per material expandable); lifetime EU spent on crafting; lifetime craft time; research tree completion % (derived)
  - **Prestige:** count; current multiplier (snapshot); highest multiplier reached; energy at last prestige; best prestige run energy
  - **Offline:** add stats here when Offline Progress ships (not tracked yet)
- [x] **UI**: Scrollable section list (Time → Energy → Cells → Production → Crafting → Prestige).
- [x] **Persistence**: SharedPreferences blob (`statistics_state`); lifetime fields survive prestige; playtime flush on pause/save/dispose + adaptive display tick; wall-clock catch-up on resume; playtime keeps running while the process is alive (`inactive` / `paused` / `hidden`).

### 3. Settings Tab
- [x] **Settings hub UI**: vertical section buttons → drill-down (Gameplay / Audio / Notifications / Debug); re-tap Settings in main nav returns to hub.
- [x] **Audio prefs**: Music / SFX / Voice volume sliders (`0…1`, mute at `0`); Chill / Focus main BGM tabs (default Chill = `main1`); persisted blob `audio_settings`.
- [x] **Gameplay**: Scientific notation toggle (existing).
- [x] **Audio playback (music)**: `AudioPlaybackPort` + `just_audio` adapter; ambient loop from selected main theme; story cues `intro` / `midgame` / `endgame` during lore flows; music volume wired; pause/resume on lifecycle.
- [ ] **Audio playback (SFX / Voice — follow-up)**:
  - SFX: main-tab switch; cell interact/level-up by type family (ice, radiation, blood, heat, …); craft reaction loop; craft complete; achievement unlock; production accelerate (shared upgrade click or cell family)
  - Voice: story dialogue VO — calm kind magician vs darker bloodstone magician
  - Skip dedicated “send feedback” SFX
- [ ] **Notifications** (local; OS wiring later): offline progress ready / cap; craft queue finished; prestige available; new story beat; lab idle reminder (default off); optional achievement push
- [ ] **Other potential settings** (catalog): reduce motion / pause cell loops; confirm before prestige; auto-expand statistics rows; language; theme; haptics; keep screen on. **Out of v1:** account / cloud save.


### 4. Achievements System
- [x] **UI (Steam-style)**: Achievements tab list — locked rows dimmed, unlocked normal; unlock date; curated global unlock % (1 decimal).
- [x] **Unlock logic + persistence**: `AchievementsService` + SharedPreferences (`achievements_state`); pure `AchievementEvaluator`; hooks into stats/cells/craft/prestige/story/UI. Preview seeds removed. Thresholds live in `achievement_thresholds.dart` (still balance placeholders). Lifetime unlocks survive prestige (not run-scoped).
- [x] **Unlock toast**: Steam-style bottom-right popup (slide/fade) on unlock and progressive mid-tier progress; debug Settings trigger + debug-only catalog entry (`debugToastProbe`, `kDebugMode` only).
- [ ] **Balance pass (follow-up)**: Revisit progressive achievements and any goals with large numbers / lifetime sums (Spark Collector, River of EU, Empty the Tank, Idle Hands, Stockpile, Merge Addict, Tree Climber, Second Chance, Multiplier Mentality, Big Spender, Million Sparks, Reaction Economy, etc.) after real playtime — tune tiers so early unlocks feel earned and late ones stay aspirational.
- [ ] **Global %**: UI still shows **curated** estimates (`AchievementPresentationExt`); replace with platform analytics / Play Games / Game Center when available (local-first game has no remote DB today).
- [ ] **Platform Integration**: Research and plan for Google Play Games Services and Apple Game Center integration.
- [x] **Achievement catalog** (no hidden; progressive marked **[P]**; numbers TBD):
  - **Onboarding:** Apprentice’s First Spark; Lab Hours **[P]**; Still Breathing; Night Shift; I Know This Place
  - **Energy:** Spark Collector **[P]**; River of EU **[P]**; Empty the Tank; Powers of Ten
  - **Cells:** Sixteen Chambers; Basic Training **[P]**; Boiling Point; Living Code; Containment Breach; Into the Dark; Maxed Out; Favorite Child
  - **Production:** Assembly Line **[P]**; Overclocked **[P]**; Dark Matter Factory; Idle Hands; Stockpile
  - **Crafting:** First Reaction; Base Kit; Merge Addict **[P]**; Pay-As-You-Go; Cold Feet; Elemental Diplomacy; First Fork; Petri Dish Marathon; First Drop; Heart of the Deep; The Stone; Tree Climber **[P]**; Hoarder; Waste Not; Speedrun Reaction; One of Everything Base
  - **Prestige:** Willing Reset; Second Chance **[P]**; Multiplier Mentality **[P]**; Big Spender Before the Fall; Quick Loop; Efficient Destiny; Best Run
  - **Story:** Dominion (Bloodstone + ending/epilogue)
  - **Flavor:** Blueprint of Dominion; Sidebar Tourist; Full Ledger; Opposite Elements; No Shortcuts; Eyes Elsewhere; Ten Distant Pings; Precision Bulk; Lab Ghost; Dedicated Apprentice; Million Sparks; Reaction Economy; Apex Obsession

### 5. Story Polish (post-features)
- [x] **First-open only**: Persist prologue + tutorial `seen` flags in SharedPreferences (stop replaying every launch).
- [x] **Persistent goal UI** — Overview: “Quest: Craft the Bloodstone of Dominion” with one-line lore.
- [ ] **Optional idle return** — rare offline dialog: magician “checking on progress” (kind early, greedier late-game).

### 6. Game Balance & Polish
- [ ] **Material-Specific Metrics**: Move away from test values (5s/5EU) to unique craft timers and costs for each material.
- [ ] **Button States**: Refine visual feedback for all button states (hover, pressed, disabled).
- [ ] **General UI/UX**: Continuous improvements to the "gaming" aesthetic across all tabs.

### 7. Monetization & Support
- [x] **Tip jar (Ko-fi)**: Support main tab — short thank-you copy + one-time tip CTA.
- [x] **Platform Integration**: `url_launcher` opens `SupportLinks.koFiUrl` (`https://ko-fi.com/denisgrudinin`) in an external browser.
- Tab order when Feedback ships: … → Achievements → **Feedback** (§8) → Support.

### 8. Closed beta in-app feedback
Goal: friends on Android/iOS can send comments (+ optional screenshots) without a separate website. Keep the game local-first — feedback is a thin outbound `HTTPS` post, not a remote game DB / Firebase / Supabase / in-app admin.
- [x] **Main tab**: dedicated **Feedback** tab in main navigation, placed **immediately before Support**.
- [x] **UI**: form on that tab — free-text comment; category (bug / balance / UX / other); attach 1–3 gallery images; Send + success/failure + retry queued.
- [x] **Auto-attach**: app version, build, platform, OS, device model (via `package_info_plus` / `device_info_plus`). Save file is **not** uploaded.
- [x] **Delivery**: multipart POST to `FEEDBACK_FORM_URL` (`--dart-define`). Recommended: **Formspree** form + **Telegram Workflow** (bot token stays in Formspree, not the app). Alternatives: Forminit/Getform or a Make/n8n webhook → Telegram. Free Formspree rejects binary files — screenshots upload to a temp host first (Litterbox by default), then URLs go in form fields / message. Host policy rejects abort the send without queuing (atomic); transient upload/network failures queue for Retry (same as form POST).
- [x] **UX extras**: in-memory queue on transient network failure + Retry; 45s cooldown; max 3 images / 2 MiB each; endpoint-not-configured message when `FEEDBACK_FORM_URL` is empty.

### 9. Offline Progress
- [ ] **Time Tracking**: Calculate the duration the user was away from the app.
- [ ] **Reward Calculation**: Grant energy, cells, and production progress based on offline time.
- [ ] **Constraints**: Implement a cap on offline progress (e.g., maximum 15 minutes) to encourage regular check-ins.
- [ ] **UI**: Show a summary dialog upon re-entering the app detailing the gains made while away.
- [ ] **Statistics**: When Offline Progress ships, add an Offline section to the Statistics tab (lifetime offline time claimed, energy/cells gained offline, etc.).
