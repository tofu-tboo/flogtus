## Implementation
- [x] 1. Add missing-autoload regression for settings modal and visual effects; observe expected failure.
- [x] 2. Add GameSettings, VisualEffects, theme integration and global modal; delegate slosh and haptic preference; use lotus panel for title and modal and simplify main2 settings callers.
- [x] 3. Verify preferences, lifecycle, input, palette and effect behavior; adapt existing menu tests; render layouts, review and record limits.

- [x] 4. Research audio taper, change native sliders to equal-dB travel with exact minimum silence, preserve saved linear gains, and verify range/bus isolation/persistence.

- [x] Use the Light lotus panel for settings, adapt control/text/scroll colors, disable modal button focus, and verify functional and rendered regressions.

- [x] Add modal enter-from-top/exit-down eased tweens, input gating and transition-aware regressions; verify paused/effects-disabled operation, overlap, resize and policy restoration.

- [x] Restore the Dark lotus modal with Light UI colors while preserving focus removal, transitions and input gating.

- [x] Add lotus slider grabbers, 4px rounded solid/dashed tracks and eyes-open/closed frog toggles; verify assets, native behavior and rendered layouts.

- [x] Dismiss on outside mouse/touch press while excluding the body/header, retaining tween input gating, and verify headless/Mobile regressions.

- [x] Reduce body typography, add three-stage LotusSlider with stable bounds and silent refresh, and verify thresholds, persistence, layout and transitions.

- [x] Move Theme last, add Default/Reverse/Jungle/Retro/Rainy/Blossom with readable two-color pairs, preserve save compatibility and startup locks, and verify all presets and layouts.

- [x] Refine Jungle and Blossom, rename existing Retro to Autumn without shifting saved indices, add a distinct Retro palette, and verify all seven themes.

- [x] Center and narrow Close, increase height, and verify shared textured-button two-pixel pressed feedback.

- [x] Move font notices out of settings into a dedicated Credits menu/modal, share modal lifecycle, omit MIT notices per user preference, and verify menu fit and modal input behavior.

- [x] Separate Credits scroll area from bottom Close, distinguish attribution and license font sizes, and use square pixel-style scroll handle.

- [x] Keep Close button node lookup and signal wiring local to each modal scene after changing the Credits hierarchy.

- [x] Keep Credits vertical scrollbar visible and enable touch drag scrolling.
