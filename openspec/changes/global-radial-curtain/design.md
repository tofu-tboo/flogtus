## Context
Existing game UI uses canvas layers 1 and 10; world sprite z indices are separate. The game has global Node autoloads and no screen transition service. Frog input is handled in _input, so a GUI-only rectangle cannot block gameplay reliably. A runtime probe confirmed Viewport.gui_disable_input suppresses both keyboard and native screen-touch callbacks.

## Goals / Non-Goals
Provide a global radial curtain, dark/light shader defaults, a full-cycle tone lock, input blocking and automatic startup reveal. Do not introduce a theme system, sequence queue, arbitrary colors, scene-switching API, dependency, new unique-name flags, or changes to gameplay order values.

## Decisions
- Add objects/curtain.tscn as autoload Curtain: Node (process always) -> CanvasLayer (layer 1000) -> full-rect ColorRect. Keep fixed child access via $.
- scripts/global/curtain.gd owns transition lifetime, tone-change validation and the viewport input lock. shaders/curtain.gdshader owns pixel-space circle geometry and palette defaults. This keeps rendering math outside the global controller.
- Shader fallback dark is (0.184314, 0.243137, 0.203922), light is (1, 0.992157, 0.976471), from existing game colors. A boolean selects the tone. Neither default needs a future theme source to exist.
- Progress 0 is fully covered; 1 is fully clear. Use SCREEN_UV / SCREEN_PIXEL_SIZE for a true pixel-space circle centered in the viewport. Explicit endpoints prevent a center-dot leak or corner residue. Full clearance hides the rectangle.
- Public API: await Curtain.fade_in() -> bool reveals; await Curtain.fade_out() -> bool covers; Curtain.set_tone(Curtain.Tone.LIGHT/DARK) -> bool succeeds only at idle progress 1. Use 0.6-second sine easing for both directions, following existing transition style.
- One shared private transition method rejects overlapping requests with false, treats already-reached endpoints as successful no-ops, and returns after the requested endpoint and input state are settled. No cancellation or queue.
- At startup capture the viewport's input-disabled flag, block immediately and reveal after one process frame. On each new cover capture the current flag; block until full reveal, then restore the saved value. Do not pause the game. Always-processing autoload keeps transitions usable while the tree is paused.
- Update existing menu integration's outdated bottom-only checks to accept the existing side entrance and await automatic curtain clearance before exercising user input.

## Risks / Trade-offs
Viewport input ownership uses the existing flag rather than a new lock framework; preserve the flag that existed at the start of the cycle. Concurrent transition requests fail explicitly. Other future code must not bypass the tone API to mutate the material mid-cycle. Only the root viewport is covered, matching the current single-window game.

## Verification plan
Write tests/curtain.gd first and observe failure without the autoload. Verify startup, native touch/keyboard/mouse blocking, endpoint semantics, tone rejection during closing/covered/opening, both tones, overlapping/no-op requests, existing input-lock restoration, pause support, persistence across scene replacement and full-rect resizing. Render actual portrait/landscape shader frames, sample circle geometry and corner clearance, then run menu input and Python resource/continuity regressions. Review the final change before completion.
