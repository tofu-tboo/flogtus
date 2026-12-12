## Why
The game needs a screen-wide startup reveal and reusable cover/reveal transitions. A persistent curtain must keep one tone throughout a cover/reveal cycle and block gameplay input until fully open.

## What Changes
- Add a global Node autoload with CanvasLayer 1000 and a full-viewport shader rectangle.
- Reveal from the center through an expanding circular opening on startup; provide awaited fade_in (reveal) and fade_out (cover) methods.
- Use light initially, with existing dark/light palette defaults in the shader for future theming.
- Permit tone changes only while fully revealed; reject changes throughout closing, covered and opening states.
- Block viewport input while covered or animating, then restore its previous input-disabled state when fully revealed.

## Capabilities
### New Capabilities
- `screen-curtain`: Persistent radial transitions, tone locking and transition input blocking.
### Modified Capabilities
None.

## Impact
New objects/curtain.tscn, scripts/global/curtain.gd and shaders/curtain.gdshader; register the scene in project.godot. Add transition/render/input checks and adapt the menu integration check's old bottom-only assertions to the already-implemented side entrance. Existing gameplay flow, generators and node unique-name flags remain unchanged. No new dependency.
