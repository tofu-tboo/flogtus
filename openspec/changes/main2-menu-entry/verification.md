# Verification

- Main2 engine integration: passes (failures=0). Covers selected font, fitting title/menu labels, no leaderboard, help/settings/back/license, early repeated Play, offscreen spawn, jump animation, input disabled during entry, real moving-leaf landing and charge/release gameplay input.
- Red checks: unchanged main2 fails font, leaderboard and Play assertions; entry animation/input checks failed before the airborne startup correction.
- Python regression suite: 2 tests pass (resource paths and generator continuity).
- Generator smoke: existing soak script with a temporary ORDER_LIMIT=100 copy, fixed 60 fps. 103 platforms generated, 43 inspections, no spacing violations or disconnections; exit 0. Full 1000-platform soak did not complete within the command lifetime; no full-soak success is claimed.
- Headless editor import and strict OpenSpec validation pass.
- Rendered title, flowing menu, settings and license inspected at 540x960 (3x the project 180x320 viewport). Gameplay render also inspected.
- Independent review found a missing entry animation; fixed and covered by a failing-then-passing assertion. Actual charge/release exposed an unused empty jump Tween; removed that allocation.

## Limits

No device touch testing or exported build. Legacy main scene/default Frog startup preserved; it still references Gamer. Existing offscreen tracker stale-UID warnings and shutdown audio-resource warnings remain; these also occur in the legacy scene. Do not treat legacy Gamer as commercially cleared by this font replacement.

## Mobile touch regression

- Confirmed that Frog and TouchScreenButton input processing are both enabled after landing. Native screen touch at the old button center works; a touch at 90% of a wider viewport misses the fixed 180x320 rectangle.
- Added `--touch` mode to the existing engine integration test. Before the fix it fails six viewport sizing/native touch assertions. After the fix all assertions pass, including viewport resizing, right-side press, charge and release-to-jump. Uses Viewport.push_input with local-coordinate InputEventScreenTouch, exercising the actual TouchScreenButton rather than bypassing it with InputEventAction.
- Keyboard engine integration and both Python regressions pass. The known legacy audio-resource shutdown warning may still appear in the keyboard run. No physical Android/iOS device test was performed, so the user's exact mobile-editor setup remains unverified.

## Immediate flow and prepared entry

- Removed the 0.6-second title-only pause and 1.8-second camera movement. The existing deferred generator starts immediately in its normal camera view; River.init_game still sets normal flow to 12 world pixels/second.
- Frog enters the tree hidden with processing disabled at (landing leaf X, visible world bottom +24). It is activated on the next frame. Offscreen indicators now start hidden until their first position update.
- Updated keyboard/touch integration checks pass. Before the change the new immediate-view/prepared-spawn checks failed. Checks now also confirm the entire jump sprite is outside the actual camera view when first shown, and control remains disabled until landing. Both Python regression tests pass.
- Rendered the first four entry frames at 540x960: no default-position frog/indicator flash was visible before entry. Physical device rendering remains unverified.

- SRP refactor: moved touch sizing and viewport resize subscription from Frog into scripts/frog/touch_control.gd attached directly to TouchControl in objects/frog.tscn. Existing native-touch/resize, keyboard and both Python regressions pass. Known audio-resource shutdown warnings remain.

## Node access convention

Only nodes already registered as unique use % access. The extra unique_name_in_owner flags, generated-fixture ownership changes and unique-reference sweep test from the mistaken broad conversion were reverted. Existing LandPoint and ChargeTimer accesses in Frog use %, as do the previously unique sound/generator/manager references. Other accesses retain $.

## Node-based presentation manager

- Added scripts/direction_manager.gd on a plain Node child of main2. Its async frog_entrance() -> bool owns camera synchronization, leaf choice, hidden/inactive preparation, entry tween, physics synchronization and frog.finish_entry(). main2 awaits it and restores its menu on false. No additional unique-name flags or completion signals were added.
- Test first failed because the required Node manager was absent. Updated integration now confirms main2 stays pending during entry and completes after the sequence, while preserving duplicate-start gating, root-level prepared spawn, landing and input activation. Keyboard and touch modes pass.
- Added an empty-landing test mode: generation is stopped and leaves removed before Play; awaiting start restores the menu, clears its start gate and creates no frog. Both existing Python regressions pass. No device/export rerun was performed for this responsibility-only move.

## Camera-free main2

- Removed Camera2D from objects/floating_generator2.tscn and its force_update_scroll dependency from DirectionManager. DirectionManager now uses the visible viewport rectangle directly. Existing legacy main and animation-preview cameras are outside this change.
- Translated gen2 active_window_t from -world_height to 0. Its bottom remains world_height-MARGIN, and the grid receives the new top offset; no placement/spacing algorithm changed.
- Updated integration first failed five camera/origin/spawn assertions. Camera-free keyboard, native touch/resize and no-landing modes now pass; both Python regressions pass.
- Actual rendered 180x320 inspection: no active camera; death world position, Wave global position, canvas position and shader center all equal (68.7468, 221.4105). Wave processing/radius progression confirmed. Wave source was not edited.
- Generator smoke with temporary 100-platform limit: 100 spawns, 38 inspections, no spacing violations or disconnections, exit 0.
- Physical device and other viewport aspect ratios were not checked for the death-wave shader. Existing shutdown audio-resource warnings may remain.

## Platforms generated fully offscreen

- The camera-removal change incorrectly moved generation into the visible viewport. Fixed gen2's generation region to Y=-350..-60 for the current 320px world: bottom=-2*MAX_R and top=bottom-(world_height-MARGIN). The grid uses the same offscreen top, and the existing regeneration tracker automatically uses the offscreen bottom. The world/viewport origin remains zero and no camera was restored.
- New tests/offscreen_generation.gd records every platform at scene-tree entry and checks its actual rotated Sprite2D/AnimatedSprite2D visual bounds. Before the fix, all six initial births failed, with maximum bottom Y=326.69 inside the view. After the fix, 23 normal-speed births across initial/menu/post-Play batches pass; maximum birth bottom Y=-23.3072. Menu regeneration and two further batches after Play confirmed at normal 12px/s flow.
- Early Play now waits for a safe visible leaf while generation continues, then runs the existing frog entrance once. A stopped empty generator still returns failure and restores the menu. Existing keyboard, native-touch/resize, no-landing modes and both Python regressions pass.
- Actual 540x960 render inspected: no platforms at startup; later a platform flows in from the top; Play proceeds after a leaf is available. No physical-device test or new 1000-platform soak was performed. Known shutdown audio-resource warnings can remain.

## Light menu button styling
The four main2 menu actions use shared nine-slice StyleBoxTexture resources: light Up for normal/hover and light Down for pressed/hover-pressed. A theme scoped to ButtonsVBox supplies dark text/icon colors, preserving secondary-page styles and native focus handling. No event script is needed.

Validation: existing touch menu regression passed (MAIN2_MENU_RESULT failures=0). A temporary engine check exercised mouse and Space press/release on all four buttons, verified inherited pixel fonts and each state texture, and rendered normal/pressed screenshots (LIGHT_BUTTON_RESULT failures=0, no script errors). Screenshots were visually inspected; strict OpenSpec validation and diff checks passed. Physical mobile input was not tested.

### Menu button follow-up
Per user request, the four main menu buttons now disable focus (including removal of the menu-return focus request), remove the Play icon, use minimum height 36 instead of 28, and keep the same dark text in normal/hover/pressed/hover-pressed/focus theme entries. Secondary-page controls remain outside this scope.
Validation: touch menu integration and temporary rendered mouse-state/layout/color checks both passed with zero failures. The updated pressed screenshot was visually inspected. Strict spec validation and diff checks passed; no physical-device test.

## Remove How to Play
Removed HowToPlayButton, SecondaryPage and its children, help/page callbacks and node references, and unused secondary-page theme styles. The menu now has Play/Settings/Exit. ButtonsVBox retains the previous 112px minimum width. The updated touch integration passed with MAIN2_MENU_RESULT failures=0, including settings/license access and gameplay entry. Strict spec validation and diff checks passed. No new rendered/device check for this removal.
