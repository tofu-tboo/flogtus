## Why
Main2 still implements settings inside a shared secondary page. The new lotus panel should frame the title and a reusable global settings modal, with settings independent of menu code and optional decorative transforms independent of gameplay.
## What Changes
- Apply lotus_panel.png as a 16px nine-slice title and modal background.
- Add SettingsModal at canvas layer 100, below Curtain 1000 and ScreenPalette 10000.
- Add GameSettings for independent Effect/BGM volume, vibration, theme and decorative-effects preferences and persistence.
- Extract landing slosh into a VisualEffects global node with cancellation/restoration and a shader-global effects_enabled flag.
- Preserve essential motion, curtain, palette and water-wave presentation; keep font license accessible from the modal.
## Capabilities
### New Capabilities
- `settings-modal`: Persistent preferences, modal lifecycle and decorative-effects control.
### Modified Capabilities
None in archived specs. Update the existing main2-menu-entry change to reflect Settings opening the global modal instead of SecondaryPage.
## Impact
New autoload scripts/scene and regression test; main2 script/scene; Floating slosh delegation; ScreenPalette theme selection; Frog jump vibration; project autoload/shader-global configuration; existing menu tests. No new dependency or new unique-name flags.
