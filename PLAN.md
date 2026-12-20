# Wobble Wheels — Assessment and Development Plan

## 1. Project summary

**Wobble Wheels** is a child-friendly, arcade-style kart racing game for
Luanti. The repository slug requested for the project is `wooble_wheels`.
The game will use a Minetest-style voxel look, short Micro Machines-inspired
courses, six predefined drivers, six themed tracks, and forgiving three-lap
races for players aged roughly 5–10.

The result must be an original Luanti game suitable for publication on
ContentDB. It must not depend on, copy, or present itself as a clone of
Minecraft, Wacky Wheels, Micro Machines, or the `kartcar` mod. Those names
describe visual or genre references in the brief, not assets or source code
to reproduce.

## 2. Initial feasibility assessment

### Feasible

- A compact standalone Luanti game with a custom race simulation, menus, HUD,
  tracks, audio, keyboard controls, and gamepad mappings.
- Forgiving arcade driving without brakes, weapons, or an intricate vehicle
  simulation.
- Three-lap short tracks, six drivers, six environments, rankings, minimap,
  a camera-view switch for looking behind, and configurable audio.
- Two independent game instances on one computer by giving each instance its
  own bind, config, port, save, and world data.

### Constraints and risks

- Luanti has no native split-screen. Local two-player remains two separate
  clients; true shared-view rendering and simultaneous keyboard control of two
  windows are out of scope. The intended input pairing is keyboard for one
  client and a gamepad for the other, with the keyboard shared for menus.
- Background gamepad input and isolation between clients depend on Luanti/SDL
  behavior and per-instance bindings; validate this on Luanti 5.17 or newer.
- In-engine vehicle synchronization, collision recovery, and controller
  behavior require real-device and child playtesting.
- Reusing Minetest/Luanti assets is only safe when each file's origin and
  license are recorded and its license permits the intended redistribution.
- A rendered rear-view mirror is potentially expensive and complicated in
  Luanti. The 180-degree camera-view switch provides a lightweight way to look
  behind without a separate mirror render.
- Polished 3D assets, music, six complete tracks, and broad input support are
  the largest production costs.
- ContentDB acceptance is a release gate. AI use must be disclosed accurately;
  generated creative media must be avoided unless policy and provenance are
  later confirmed.

### Recommendation

Build the smallest vertical slice first: one kart, one track, one driver,
local race state, keyboard/controller input, two opponents, HUD, and a
complete restart flow. Prove the driving and child-friendly feedback before
creating all six tracks or importing a large amount of art.

## 3. Product goals

### Core experience

- Simple, readable controls: steer left/right, accelerate, and reverse, with no
  separate brake or shooting mechanics.
- Keyboard support for WASD and arrows, including a slow reverse gear.
- Gamepad support through Luanti 5.17 or newer input mapping, including one
  real-device-validated 8BitDo controller for the keyboard-plus-gamepad setup.
- Six selectable drivers with fixed, original names and clearly different
  appearances.
- Six short tracks with distinct, family-friendly themes.
- Exactly three laps per race unless a later user-tested setting is required.
- A live finishing order and visible progress.
- Optional minimap and a camera-view switch for looking behind.
- Forgiving kart contact: only a short slowdown and/or wobble, never
  large penalties or race-ending collisions.

### Terrain and effects

- Grass reduces speed.
- Water reduces speed and produces a splash effect without trapping players.
- Oil causes temporary reduced traction and a visible dirty appearance.
- Track geometry contains guardrails or recovery zones that prevent the
  player from becoming permanently stuck.
- Effects must be short, legible, safe for children, and never rely on
  flashing imagery.

### Accessibility and child safety

- No accounts, chat, purchases, analytics, advertising, external links
  presented to children, or collection of personal information.
- Large, high-contrast UI text and controls.
- Configurable music and effects volume, including independent mute options.
- Pause/restart flows that can be operated without a keyboard.
- UI validation at multiple supported desktop aspect ratios and scale settings.
- Color must not be the only means of conveying track or driver state.

## 4. Out of scope for the first release

- Online networking and matchmaking.
- Native split-screen.
- Weapons, attacks, jumps as pickups, or combat.
- Track or vehicle editors.
- Procedural tracks.
- Paid, licensed, or uncertain-provenance assets.
- Touch controls and optional reduced-motion/high-contrast modes.
- Copying game layouts, models, code, audio, branding, or distinctive trade
  dress from Wacky Wheels, Micro Machines, `kartcar`, or Minecraft.

## 5. Proposed game architecture

Create a standalone game rather than a mod layered on a large dependency:

```text
wooble_wheels/
  game.conf
  game/
    init.lua
    mods/
      ww_core/          # settings, registries, shared data structures
      ww_vehicle/       # kart motion, surfaces, collision response
      ww_race/          # checkpoints, laps, rankings, finish/restart
      ww_tracks/        # track definitions, entities, spawn points
      ww_drivers/       # six predefined driver definitions and models
      ww_ui/            # menus, HUD, minimap, camera view
      ww_audio/         # music/effects routing and volume handling
      ww_assets/        # original project assets and provenance metadata
      ww_test/          # unit tests and test-only fixtures
  textures/
  sounds/
  models/
  docs/
  .github/
  README.md
  LICENSE.md
  PLAN.md
```

### Runtime design

- Use data-driven registries for tracks, drivers, surfaces, audio, and UI
  layout.
- Keep physical movement in a small deterministic module so it can be unit
  tested without rendering.
- Separate authoritative race state from HUD presentation.
- Represent checkpoints as ordered track data, not duplicated UI logic.
- Build ranking from lap, checkpoint, and progress values plus stable tie
  breaking.
- Apply a capped contact impulse and wobble timer; do not add permanent damage.
- Route every sound through music or effects volume settings.
- Keep all optional visual overlays independent so they can be disabled
  without affecting race behavior.

### Dual-instance strategy

Provide launch scripts and documentation for two local instances with:

- Distinct `--config`, `--world`, and game data paths.
- Distinct ports if networking is enabled.
- No assumptions about a single global lock file.
- One keyboard-controlled client and one gamepad-controlled client.
- Bind gamepad actions only in the gamepad client's configuration; launch that
  client with SDL background joystick events enabled.
- Use the keyboard to navigate each client's menus, focusing one window at a
  time. Keyboard gameplay remains limited to the focused client.
- A deterministic no-network smoke test for each instance.

## 6. Asset and licensing plan

1. Prefer original, clearly licensed, and reusable Minetest/Luanti ecosystem
   assets from authors whose licenses permit inclusion.
2. Maintain `docs/ASSET_CREDITS.md` or an equivalent machine-readable manifest
   with, for every external file:
   - source URL and original author;
   - upstream version/commit;
   - exact files used;
   - modifications;
   - license and license URL/text;
   - whether redistribution and modification are allowed;
   - required notices.
3. Keep source code and media license notices distinct where appropriate.
4. Include the applicable license texts in `LICENSE.md` and do not overwrite
   stronger per-file attribution requirements.
5. Use only audio from a source whose license permits Luanti redistribution and
   record attribution per sound.
6. Do not copy Minecraft branding, names, textures, models, sounds, or trade
   dress. Use “voxel/Minetest-style” wording instead of Minecraft claims.
7. Add an automated pre-release check that fails when an asset lacks a
   manifest entry or a required license is absent.

An initial compatible target is MIT for original project code and separate,
explicit licenses for media. Final licensing decisions must not be made by
assuming imported works have the code license.

## 7. AI contribution policy

AI may assist with planning, coding, refactoring, test generation, and
research. It must not silently supply the game's final creative identity or
unverified copied content.

- Disclose AI assistance in `README.md`, the ContentDB package field, and the
  release notes when applicable.
- Credit significant AI-generated content where required by ContentDB.
- Prefer human-created, appropriately licensed art and audio.
- A maintainer must understand, review, and test all AI-assisted code.
- Do not present forum discussion as an official blanket ban. The official
  ContentDB guidance observed for planning allows AI-generated content but
  requires accurate ContentDB disclosure, with significant generated assets
  also credited in the license file.
- Keep provenance and prompts/work records where useful for later disclosure,
  while never committing private data, credentials, or third-party secrets.
- Commit messages must stay concise and must not claim or credit Copilot as an
  author.

## 8. Development tooling and local environment

Use the installed Luanti desktop entry for manual testing and verify it with
command-line headless startup and logs for smoke tests. The VS Code setup
should provide:

- Lua formatting/linting and syntax diagnostics.
- A test task for deterministic Lua modules.
- A launch/smoke-test task for the local Luanti installation.
- Tasks for starting a second isolated instance.
- License/provenance validation.
- Optional model/texture inspection and audio playback tasks.

Only add development dependencies that are reproducible on the repository's
supported platform. Document versions, installation, and VS Code tasks rather
than relying on machine-global assumptions.

## 9. Testing strategy

### Unit tests

Test deterministic logic for:

- acceleration caps and steering response;
- grass, water, and oil modifiers and effect expiry;
- checkpoint/lap advancement and anti-skip behavior;
- ranking and tie handling;
- forgiving collision response;
- recovery placement;
- settings defaults and clamping;
- asset-manifest coverage.

### Integration and smoke tests

- Start Luanti with the game and load a known test map.
- Join, spawn, select driver, race, finish, restart, and quit.
- Validate missing/invalid asset failures visibly in logs.
- Start two isolated instances and verify the keyboard controls only the
  focused client while the gamepad controls the background client.
- Confirm the controller does not move both racers, menus can be handled in
  sequence with the keyboard, and controller reconnect works.
- Exercise keyboard and gamepad controls independently.
- Confirm audio sliders affect only their intended buses.

### Manual acceptance testing

Use test players from the target age range only with appropriate adult
consent and supervision. Track:

- time to start a race without help;
- time to complete a lap;
- stuck/recovery frequency;
- accidental exits or menu confusion;
- comprehensibility of track hazards and ranking;
- readability on supported desktop layouts.

## 10. Milestones

### M0 — Repository and policy baseline (complete)

- Establish the repository structure and basic game metadata.
- Add the README, manual outline, split license, attribution manifest, AI
  disclosure, and contribution guidance.
- Add VS Code tasks and deterministic test infrastructure.
- Record target Luanti version and supported platforms.

**Exit criterion:** clean installation, documented development commands, and
a passing baseline CI/license check.

**Completion record:** Linux desktop is the initial supported target, with
Luanti 5.17 or newer, to use its initial built-in gamepad support. The
keyboard-plus-8BitDo controller setup has been manually verified. Revalidate
physical gamepad behavior after Luanti runtime upgrades. Asset-credit coverage
passes locally and is enforced by the policy workflow. VS Code tasks and
contributor guidance document both checks.

### M1 — Driving vertical slice (complete)

- Implement one playable kart rig with shared movement settings.
- Add steering, acceleration, grass/water slowdown, collision slowdown, and
  bounded track movement.
- Add keyboard/controller input. Touch controls are deferred for now.
- Add one compact test track, three checkpoints, three laps, ranking, and
  restart.
- Include temporary correctly licensed or project-original placeholder media.

**Exit criterion:** a complete three-lap race is easy to enter, understand,
finish, and restart using keyboard and controller. Touch is deferred.

**Completion record:** the playable vertical slice is complete. It includes a
kart rig with credited placeholder media and custom attached details,
deterministic steering and acceleration, terrain slowdown, forgiving contact,
bounded track movement, ordered checkpoints, three-lap completion, ranking,
and restart across the playable tracks. Tests cover driving, track progress,
and bot completion. Luanti's configurable controls provide keyboard and
controller input. Manual keyboard-plus-8BitDo controller validation is
complete.

### M2 — Race system and HUD (complete)

- Add finish order and pause; driver and track selection are implemented.
- Start each player's race immediately after they join the track; late joiners
  must not interrupt races already in progress.
- Add optional minimap (implemented; toggle with Luanti's minimap key) and
  support looking behind by cycling to the 180-degree camera view. A separate
  rear-view mirror is not needed.
- Add local bots or recorded trajectories for visual race validation (a local
  bot is available with `/bot`).
- Add configurable music/effects audio buses.
- Add oil, dirt, splash, and wobble feedback.

**Exit criterion:** all race state remains correct after pauses, resets,
out-of-bounds recovery, collisions, and abandoned races.

**Status check:** driver/track selection, audio buses, the minimap, dirt and
splash effects, and live same-track ranking/finish order are implemented.
`/bot` adds or removes one local bot per track; it varies its racing line and
pace and completes three laps on each current track in deterministic tests.
Racers block one another, slow briefly on contact, and play a short audio cue.
Bots use distinct random names above their karts. The first player to join is
the race host and selects the open course; later joiners choose a driver and
join it. Each player's race starts immediately upon joining, and restarting
only resets that player's race. Z (Zoom) or `/pause` pauses and resumes that
player's race while others continue. `/recover`
returns a kart to its last safe track position without changing lap or elapsed
time. The Flower Meadow oil slick reduces steering grip and displays a
warning; collisions slow and visibly wobble karts. Leaving players already
have their race objects cleaned up and the host role handed to a remaining
racer. Deterministic tests cover immediate race starts, pause, recovery, oil,
and collision behavior. Manual multiplayer pause/recovery acceptance is
complete. The front-facing 180-degree camera view replaces the planned mirror.

### M3 — Complete content (complete)

- Create six original tracks with six distinct themes.
- Keep Flower Meadow simple; make each subsequent track progressively more
  complex, with curves and varied layouts while remaining child-friendly.
- Add six predefined drivers with fixed names and visual distinction.
- Replace temporary content with cleared assets.
- Tune each track for short, child-friendly races and no permanent traps.
- Add course introductions and in-game guidance.

**Exit criterion:** every track/driver combination completes three laps and
uses only approved, documented media.

**Completion record:** six themed tracks and six visually distinct named
drivers are complete. The project maintainer has checked every track/driver
combination, child-friendly race tuning, and that courses have no permanent
traps. Deterministic tests exercise three-lap driving and multiple bot routes
on all six tracks, and the asset-credit checker passes. In-game checkpoint
markers, arrows and wrong-way feedback guide racers; the README briefly
describes the six courses.

### M4 — Multi-instance, performance, and input support (complete)

- Document how to launch and configure two local instances.
- Validate controller reconnect and focus behavior.
- Profile six-driver races and tune the camera-view switch/minimap.
- Validate keyboard/gamepad play across supported desktop UI scales/aspect
  ratios and configure independent music/effects volume.

**Exit criterion:** two local instances remain stable with one keyboard player
and one gamepad player; the keyboard can navigate menus for both, and the
supported desktop target maintains a usable frame rate.

**Completion record:** the project maintainer confirms M4 acceptance for the
two-instance keyboard/gamepad setup, focus behavior, performance, camera and
minimap. Keyboard and gamepad are the supported input scope; touch controls
and optional reduced-motion/high-contrast modes are out of scope.

### M5 — Publication candidate (complete)

- Perform provenance and license audit.
- Complete README, standalone user manual, changelog, ContentDB listing draft,
  and AI disclosure. Package screenshots are supplied separately and are not
  tracked in this repository.
- Run all automated and manual acceptance checks.
- Test a clean ContentDB-compatible package install.
- Review current official package inclusion, copyright, and distribution
  requirements.
- Tag a reproducible release and prepare the ContentDB listing.

**Exit criterion:** release has no unresolved critical defects, license gaps,
undisclosed significant AI content, or trademark/copying concerns.

**Completion record:** README, standalone manual, changelog, AI disclosure,
asset provenance, and ContentDB listing preparation are complete. The listing
draft is kept locally and is not part of the repository. The current ContentDB
policy and licensing guidance were reviewed on 2026-12-20; the automated
asset-credit check and clean package-install tests pass. The maintainer
supplies the required genuine package screenshots separately from the
repository. A reproducible `v0.2.0` tag is created on the committed tree.

## 11. Definition of done

The first public release is complete only when:

- all six tracks and six drivers are playable;
- races are three laps and cannot be invalidated by simple checkpoint abuse;
- keyboard play and the keyboard-plus-gamepad two-instance setup work on
  Luanti 5.17 or newer;
- the minimap can be enabled or disabled, and players can switch to a
  180-degree camera view to look behind;
- collision and terrain behavior are forgiving and tested;
- music and effects volumes can be configured independently;
- a race, pause, restart, and finish flow works without errors;
- two independent Luanti instances can run on one computer;
- all UI surfaces work at agreed minimum desktop resolutions and scale;
- the README, user manual, AI disclosure, and `LICENSE.md` are complete;
- each redistributed asset has a recorded source, author, license, and
  required notice;
- no unresolved Minecraft-related marks or copied content remain;
- automated tests and clean-install smoke tests pass;
- the package has been checked against current Luanti and ContentDB
  publication guidance.

## 12. Decisions required before content production

The repository and planning work do not need these answers, but they should be
resolved before their dependent milestones:

1. Luanti 5.17 or newer is the minimum for the first supported release.
2. Which platforms are release targets: Linux, Windows, macOS, Android, or a
   subset?
3. Are the six track themes fixed now, or should they be selected after the
   initial playtest?
4. Are fixed driver names provided by the project owner, or may the project
   propose them?
5. Is a single track meant to contain AI-controlled racers, or is it only
   local human-driven timing/ranking at first?
6. Should the two-instance experience be networked through local Luanti
   multiplayer, or is independent single-player play sufficient?
7. What minimum hardware/performance target should guide camera and map
   rendering?
8. Is the preferred repository/license model for original code MIT,
   LGPL-2.1-or-later, or another OSI-approved license?
9. Should all original media use CC0, CC BY, or another clear separate media
   license?
10. Which physical gamepad is available for validating background input and
    the keyboard-plus-gamepad two-instance setup?

## 13. Immediate next actions

1. Confirm the decisions above.
2. Create the M0 repository scaffold.
3. Verify the exact installed Luanti version and start options.
4. Select and record the supported toolchain.
5. Prototype only the M1 movement and race loop.
6. Review the prototype with child-safe usability criteria before producing
   six-track content.

## 14. Planning references

- Luanti creator documentation: <https://docs.luanti.org/for-creators/>
- ContentDB package policy and guidance:
  <https://content.luanti.org/policy_and_guidance/>
- ContentDB review policy:
  <https://content.luanti.org/reviews_policy/>
- Forum discussion requested by the brief:
  <https://forum.luanti.org/viewtopic.php?t=32805>
- Existing `kartcar` package used only as a non-copying comparison:
  <https://content.luanti.org/packages/apercy/kartcar/>

The policies and external project pages above must be rechecked before
publication because they can change.
