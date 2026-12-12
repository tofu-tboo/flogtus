## Context
main2 has an unconnected vertical menu, a 180x320 viewport, and a self-starting FloatingGenerator2 (the former camera at (90,-160) is removed). Leaves already flow downward. Frog currently initializes asleep on a platform; spawning it in the air requires an opt-in startup that does not immediately run its floor check. Existing generator soak tests use main2 as their fixture.

## Goals / Non-Goals
Implement the requested top title, delayed descending leaves, four existing menu actions and Play-triggered offscreen frog. Use Press Start 2P and retain its OFL text. Preserve main.tscn, the project startup scene, generation geometry and default Frog startup. No leaderboard, skins, score persistence, restart flow or new dependency.

## Decisions
- Preserve the green pixel art and vertical text menu. Title is 16px at the top, menu text 8px with 28px rows; 180px is too narrow for the previous 24px title with this font.
- main2.gd owns menu actions and start gating. A scene-local DirectionManager extending Node owns presentation sequences, starting with async frog_entrance() -> bool. main2 awaits the method; the manager chooses the leaf, creates/positions/animates the frog, and calls frog.finish_entry() before returning true. If no landing leaf is visible yet, it waits while generation is running; it returns false if generation is stopped and no leaf exists, allowing main2 to restore the menu. Remove the generator Camera2D entirely and keep the viewport canvas transform at identity. Keep world/viewport origin at zero, but place the generation window entirely above the viewport: bottom=-2*Floating.MAX_R, height=world_height-MARGIN, top=bottom-height. This leaves clearance for the largest rotated sprite. The existing tracker follows the same offscreen window bottom to regenerate the next batch before it flows into view. Start normal river speed before deferred generation. Do not change the generator algorithm.
- Play is single-shot and waits one frame for initial deferred generation. Wait for and choose a visible leaf, prepare a hidden process-disabled frog at the target leaf X and viewport bottom +24 world pixels, add it to the scene, then activate/show on the next frame and tween it onto the moving leaf. Offscreen indicators start hidden until their first position update. Reuse its landing and input logic after arrival; disable input during entry. Airborne startup is opt-in on Frog, retaining legacy startup by default.
- How to Play and Settings use a small inline menu page with Back. Settings toggles existing Master audio; no persistence is added. Exit quits.
- Keep the font license accessible in Settings via a resource loaded as text, ensuring its notice is bundled rather than relying on export text filters.
- Move the generator-only soak fixture to the existing generator scene so main2's menu speed/camera no longer affect generator verification.

- The actual charge/release integration check exposed an unused empty jump Tween in Frog; remove that unused allocation to prevent an engine error on the first gameplay jump.

- Touch input remains the existing TouchScreenButton/Jump action. Its own scripts/frog/touch_control.gd owns the viewport size_changed connection, initial fitting, shape size and centering; fixed 180x320 coverage missed right-side touches in wider views. make_controllable re-enables Frog input and shows the control together for all callers.

## Risks / Trade-offs
The generator keeps its existing geometry and continuous physics flow. World origin is the viewport origin; no camera scroll synchronization remains. The generator window and grid offset are above the viewport; spacing/continuity algorithms remain unchanged, and regeneration uses that offscreen window bottom. Menu and Play do not pause generation. The sequence manager remains a plain Node with one method per implemented sequence; no registry, base class, extra completion signal or Node2D transform is needed. Integration tests check immediate Play, moving-target landing, no duplicate frog and retained default startup. No runtime dependence on Google Fonts.

## Verification
Engine integration script tests title/menus/font, intro camera/leaf flow, help/settings, one offscreen frog and controllable landing. Run existing Python resource and generator checks, headless import, and inspect rendered 180x320 and scaled portrait captures. Keep all OpenSpec task statuses tied to actual evidence.
