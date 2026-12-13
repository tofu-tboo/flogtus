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
