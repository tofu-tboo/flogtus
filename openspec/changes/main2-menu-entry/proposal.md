## Why
main2 is the new gameplay entry point, but its menu is unconnected and uses a generic font. Establish the requested immediate river flow and prepared frog entry and Play-triggered offscreen frog arrival using a font with explicit redistribution permission.

## What Changes
- Use Google Fonts Press Start 2P for main2, bundling its SIL OFL 1.1 notice.
- Keep the title at the top; start generation above the viewport immediately and let leaves flow into the title screen.
- Retain Play, How to Play, Settings and Exit in the vertical menu; remove Leaderboard.
- Play hides the menu and spawns one frog outside the view, entering onto an existing leaf before accepting gameplay input.
- Provide small help/settings panels for the retained buttons.

## Capabilities
### New Capabilities
- `main-menu`: Main2 presentation, menu actions and offscreen gameplay entry.
### Modified Capabilities
None.

## Impact
scenes/main2.tscn, a scene-local menu script, an opt-in airborne startup on Frog, font assets/license and an engine integration check. Reuse FloatingGenerator2 and preserve its generation algorithm, the legacy main scene and the configured startup scene. No new dependencies or leaderboard service work.
