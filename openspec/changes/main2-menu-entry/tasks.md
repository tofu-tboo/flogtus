## 1. Main2 menu and entry
- [x] 1.1 Add an engine integration test for licensed typography, intro flow, secondary pages and repeated early Play with offscreen spawn and landing; run it and confirm failure before implementation.
- [x] 1.2 Apply Press Start 2P and license, top title and four-button menu; implement the intro, help/settings/notice and single-shot Play on main2 with opt-in airborne Frog startup, preserving legacy behavior.
- [x] 1.3 Isolate the existing generator soak fixture from main2 menu behavior and run integration, resource-path, generator, headless import and rendered layout checks.

## 2. Mobile touch regression
- [x] 2.1 Reproduce the fixed-width touch dead zone with native screen-touch events, fit the existing TouchScreenButton to the viewport and resize events, and centralize input reactivation in make_controllable; verify keyboard, touch, entry gating and resize regression tests.

## 3. Immediate generation and prepared frog entry
- [x] 3.1 Update regression tests for generation on the first frame and hidden inactive offscreen preparation, remove the title-only camera delay, initialize indicators hidden, and verify touch/keyboard entry and landing.

## 4. Presentation responsibility
- [x] 4.1 Move leaf selection, prepared frog creation, entry tween and finish_entry into a Node-based DirectionManager.frog_entrance; main2 awaits it and restores its menu on failure. Verify the manager type, awaited completion, duplicate-start protection, prepared spawn, landing and keyboard/touch regressions.

## 5. Remove main2 camera
- [x] 5.1 Remove the gen2 Camera2D and DirectionManager camera dependency, translate the generation window to positive viewport coordinates, and verify camera absence, identity canvas transform, visible startup/entry, touch/keyboard/failure regression and the wave death center in the base portrait viewport.

## 6. Offscreen continuous generation
- [x] 6.1 Reproduce on-screen births; place the generation window above the viewport with rotated-sprite clearance, let early Play await an incoming landing leaf, and verify normal-speed initial/menu/post-Play generation batches all spawn fully offscreen, plus existing touch/keyboard/continuity regressions.

- [x] Apply light Up/Down nine-slice textures to the four main menu buttons, preserve native input/focus behavior and secondary page styling, and verify rendered press/release states.
