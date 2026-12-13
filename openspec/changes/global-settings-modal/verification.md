## Verification
- Before implementation, tests/settings_modal.gd failed with the expected missing SettingsModal/GameSettings/VisualEffects autoload assertion.
- `godot --headless --path . --script tests/settings_modal.gd`: SETTINGS_MODAL_RESULT failures=0. Checks independent audio buses, preferences persistence, malformed input defaults, theme locking, paused UI/native close input, underlying input isolation, prior pause-state restoration, overlapping and freed slosh targets, immediate original-scale restoration, and essential curtain operation with effects disabled.
- A subprocess launch verifies saved Reverse theme colors are applied while the startup curtain is still covered. This caught and fixed ready-time theme initialization being blocked by the runtime curtain lock.
- Device Back regression simulates notification followed by the window go_back_requested signal, verifies automatic quitting remains disabled throughout dispatch, then verifies deferred close restores the policy. License Back and reopening title reset are covered.
- Existing tests/main2_menu.gd passed keyboard, touch and no-landing modes, each with MAIN2_MENU_RESULT failures=0; touch was rerun after the startup fix.
- Existing tests/curtain.gd and tests/screen_palette.gd passed with zero failures after theme integration.
- `python -m unittest discover -s tests -p 'test_*.py'`: 2 tests passed.
- Rendered main2 with Mobile Vulkan renderer (software llvmpipe), inspecting title, portrait/landscape modal and license screenshots. Modal bounds and control minimum widths passed SETTINGS_RENDER_RESULT failures=0. License uses its own scroll region with Back remaining visible; line spacing was increased for readability.
- Independent review identified device-Back dispatch ordering and title reset issues; both were fixed and covered by regression tests. No unresolved review findings remain.
- Strict validation for global-settings-modal and main2-menu-entry, plus git diff --check, passed.

## Limits
No physical Android/iOS device or exported build was tested. Actual haptic strength, device support and Android VIBRATE export permission still need device/export verification; no export preset exists in this repository. Main2 currently has no music player, so the music slider controls the existing BGM bus and will apply to audio routed there, including legacy scene audio. Current optional transform is leaf slosh; future decorative shaders can read global uniform bool effects_enabled. Essential movement, charge indicators, water waves, palette and curtain intentionally remain enabled. Existing offscreen tracker UID fallback and some menu-test shutdown resource warnings remain.

## Transparent overlay, centered title and audio taper
Removed the color-drawing Backdrop while keeping the full-screen modal input-catching Control. Title content margins are now symmetric (12px top/bottom). SecondaryPage remains because How to Play still uses it. Mobile-rendered title/modal layout and full settings-modal regression passed after these presentation changes.

Reviewed official AudioServer documentation and Microsoft audio-taper guidance. AudioServer.set_bus_volume_linear already performs the linear-to-dB conversion; changing only the server method would not change slider response. Both native sliders now traverse -60..0 dB in 1dB increments, with the minimum converted to exact zero gain. UI converts saved linear gains back to dB without emitting updates. The stored gain format and bus routing remain unchanged.

Updated the existing engine regression first: 9 expected failures against old slider behavior. After implementation: SETTINGS_MODAL_RESULT failures=0, covering equal-dB steps, minimum silence, maximum unity gain, independent buses and persisted gain/display round trip. Strict OpenSpec validation and diff checks passed. Perceived loudness still depends on source material, listening equipment and environment; no physical-device listening calibration was performed.

## Light settings modal
Replaced the modal panel with lotus_panel_light.png using its own StyleBoxTexture, preserving fixed 16px corners. Darkened label/button/license text, slider tracks/thumbs, toggle icons and scroll grabbers. Added three small SVG theme icons for contrast. Disabled focus on Theme/License/Close and both CheckButtons; removed automatic focus on opening. Native sliders retain keyboard operation.

Validation: full settings regression passed with zero failures, including button focus assertions, dB volume mapping, input isolation, save/load, Back behavior and effects. Mobile-rendered portrait/landscape/license layout checks passed with zero failures and were visually inspected. Basic and Reverse theme renders were inspected; final basic-theme rendering used isolated XDG_DATA_HOME directories to avoid preference interference. Strict OpenSpec validation and diff checks passed. No physical-device verification.

## Directional modal motion and Dark palette
Added essential UI travel in SettingsModal: 0.3s cubic ease-out from above, 0.25s cubic ease-in downward on exit. Normalized CanvasLayer offset follows current viewport height without moving container-managed children. Awaited open/close finish at settled endpoints, busy calls are rejected, and controls/Back are consumed during travel. Existing viewport input flag ownership stays with Curtain. The previous pause/Back policy is restored only after exit has hidden the overlay. Modal controls remain unfocused.

The modal was subsequently restored to the original Dark lotus panel with light text, track/thumb/toggle/scroll indicators and close-button outline. Added matching Light SVG icon variants; the main title remains Light.

Validation: the new modal_transition regression first failed on missing transition support and then passed, including above-screen spawn, downward travel, visible mid-entry and exit input blocking, overlap rejection, effects-disabled travel and resize/reopen. Existing settings-modal and touch-menu regressions passed after adapting callers to await settled transitions. A Mobile Vulkan motion preview captured entry/center/exit and passed; the final Dark modal portrait/landscape/license preview passed its layout checks and was visually inspected. Independent review found no new async/input/lifecycle issues. SVG imports were completed before final regression runs; final editor import had no resource errors. Strict spec validation and diff checks passed. Physical touch devices were not tested.

## Framed modal heading
Wrapped the modal heading in a centered PanelContainer using rounded_panel_light.png and dark centered text, reusing it for the license heading. Updated owned-node references and the reopen regression. Settings-modal regression and Mobile portrait/landscape/license layout render passed with zero failures; screenshots were visually inspected. Strict spec validation and diff checks passed. No physical-device check.

## Overlapping heading and padding
Moved the Light heading outside ScrollContainer into an overlay anchor under the modal panel. It now stays fixed and centered on the panel top edge, with half its height extending above it. Symmetric 10px padding increases the heading to at least 30px; body top spacing prevents overlap. Header placement accounts for the panel style's content origin, and viewport fitting reserves outside-header room.

Added geometry assertions first: old layout failed overlap and height checks. Updated settings regression passed with zero failures. Mobile portrait/landscape/license layout rendering passed and was visually inspected. No physical-device check.

## Game-themed controls
Reused the third 34x34 frame of lotus_flower_small.png, trimmed losslessly to its existing 20x20 opaque bounds, as the native slider grabber. Added 4px-high solid and dashed track textures with crisp rounded pixel caps: the filled texture stretches its center with fixed 2px caps; the unfilled 8px dash + 4px gap tile repeats horizontally. Explicit pixel caps avoid tiny antialiased corners being flattened by the global two-color shader.

Generated a front-facing two-color open-eyed frog face using the built-in image tool, then edited it to closed eyelids. Prompt set: friendly front-view frog head only, coarse 24x18 logical pixel grid, opaque cream face with dark green pupils/mouth/outline, transparent exterior; second prompt changes only open pupils to sleeping eyelids while preserving the head and smile. Normalized the selected outputs to 24x18 and the existing two-color palette. Matched body/mouth pixels and silhouette across both files; only visible eye pixels differ, with identical binary alpha. Assets: slider_lotus_grabber.png, toggle_frog_on.png, toggle_frog_off.png, slider_fill_light.svg and slider_dashes_light.svg under textures/ui.

Existing settings and transition regressions passed with zero failures, including native toggle interaction and busy-state input blocking. Added track-height assertions both returning 4px. Mobile portrait/landscape/license rendering with partial slider values and opposite toggle states passed layout checks and was visually inspected, including enlarged rounded caps. Final strict spec validation and diff checks passed. Physical-device touch/visual calibration remains untested.

## Outside-press dismissal
Added left-mouse/touch press dismissal outside both the body and protruding header, using each Control's inverse canvas transform to hit-test local bounds. Outside presses are consumed before starting the existing saved/awaited downward exit. Inside input remains native, dragging/releasing does not dismiss, and the existing busy guard still blocks all transition input.

Updated modal_transition first: old behavior failed 3 outside-dismissal checks. After implementation, headless and Mobile Vulkan runs both passed with MODAL_TRANSITION_RESULT failures=0, including outside mouse/touch, body/header exclusion, retained pause during exit and prior transition regressions. The complete settings regression also passed. Strict spec validation and diff checks passed; no physical-device input test.

## Smaller type and progressive lotus slider
Body font reduced 8 -> 7 while header stays 10. Added the dedicated LotusSlider HSlider script with source-sheet atlas stages (smallest/next/next) over thirds of travel. Fixed 28x28 texture bounds for normal/hover/disabled states avoid resizing the control during dragging. Silent display refresh also updates the visual stage without modifying stored audio gain.

Added assertions before implementation; old behavior failed 11 font/frame/bounds assertions. The updated full settings regression passed with zero failures at -60/-41/-40/-21/-20/0 dB, covering both sides of third boundaries and maximum, visible frame extents, constant bounds, font sizes and silent refresh. Existing modal-transition/outside-dismissal regression passed. Mobile portrait/landscape/license rendering passed; the render helper additionally verifies Close is fully enclosed by the scroll viewport. Inspected partial slider values showing distinct middle/large flowers and the smaller body text. Strict spec validation and diff checks passed. Physical-device input calibration was not performed.

## Final theme control and six presets
Theme now appears after the other list entries, immediately before Close. Names: Default, Reverse, Jungle, Retro, Rainy, Blossom. Existing saved indices 0/1 remain compatible; Default/Reverse still use the exported base palette and its swap.

| Theme | Dark role | Light role | Calculated contrast |
|---|---|---|---|
| Default | #2F3E34 | #FFFDF9 | 11.12:1 |
| Reverse | #FFFDF9 | #2F3E34 | 11.12:1 |
| Jungle | #244A36 | #DCE8C4 | 7.77:1 |
| Retro | #4E4034 | #E8D8B5 | 7.08:1 |
| Rainy | #304653 | #DCE7EA | 7.83:1 |
| Blossom | #563F50 | #F1DFE7 | 7.40:1 |

The gsp-color color-selection/contrast approach was used within the existing explicitly two-color game model; no unused 11-stop color scales or new theme framework were added. Foreground/background contrast uses sRGB relative luminance, not an empirical claim about every player's eye comfort.

Tests first failed 14 theme/order/persistence/cycle assertions against the old two-theme implementation. Updated settings regression passed with zero failures, covering all six distinct palettes, >=7:1 contrast, cyclic order, save/load and a separate process restoring Blossom while startup curtain is covered; existing Reverse startup and covered-color rejection remain covered. Modal transition/outside-dismissal regression also passed. Mobile Vulkan screenshots of all six themes passed cycle/name-fit/Close visibility and framebuffer-color checks, SIX_THEME_RENDER_RESULT failures=0; the six-theme comparison was visually inspected. Strict spec validation and diff checks passed. No physical-display calibration or real-device test.

Palette refinement supersedes the earlier six-theme table: Jungle #235333/#D5EEA5; former Retro retained as Autumn #4E4034/#E8D8B5; appended Retro #49385C/#F4DEB1; Blossom #85536E/#F1DFE7. Seven-theme persistence, cycling, startup and minimum 4.5:1 contrast regression passed with isolated XDG_DATA_HOME.

Button polish: main-menu buttons and modal Close share objects/menu_button_theme.tres, with light up/down textures and stable dark text. Content padding compensates the pixel font’s visible glyph alignment. Rendered modal checked; settings regression rerun.

Close resized to centered 96x32; panel height increased to 272 to retain full visibility. Shared button pressed style changes top/bottom content margins from 5/7 to 7/5, keeping total padding constant and moving content two viewport pixels. Native pressed-state render and release restoration checked on Settings and Close; seven-theme render and settings regression passed. At 3x raster scale, Close glyph top edge rounds by one screen pixel while its bottom edge moves six screen pixels.

Credits migration: settings font-license UI removed; CreditsButton opens separate global CreditsModal with font attribution and packaged OFL 1.1 text only (no MIT notice). Shared menu_modal lifecycle preserves transition blocking, outside dismissal and pause/Back policy. Isolated settings, modal-transition and main2 --no-landing tests passed. Mobile renderer preview passed menu/Close bounds, scrollable notice, outside dismissal and reopen reset checks. Screenshots inspected at 180x320 logical resolution. Asset/audio authorship and production-device behavior remain unverified.

Follow-up fix: moved Close lookup and signal connection from shared MenuModal into each scene-specific script because Settings and Credits have different child layouts.

Credits scrolling follow-up: vertical scrollbar set to always visible; ScrollContainer drag deadzone set to 8 logical pixels for touch scrolling.

Scrollbar follow-up: applied Credits theme directly to ScrollContainer and made its child RichTextLabel pass pointer/touch drags to the parent. Removed unsupported VScrollBar width constant; pixel handle now derives visible width from square StyleBox margins.
