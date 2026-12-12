## Context
The existing curtain is on CanvasLayer 1000 and owns its own fallback source colors. No screen-reading shader or theme service exists. No main specs have been archived yet.
## Decisions
Add ScreenPalette as Node -> CanvasLayer 10000 -> full-rect ColorRect, mouse_filter IGNORE, process ALWAYS. Read the composited screen with a nearest-filtered screen texture. Classify screen luminance using Rec.709 weights and a fixed 0.5 threshold, as requested: below threshold outputs dark_color, otherwise light_color. Only these two opaque colors are rendered.
Export dark_color/light_color from scripts/global/screen_palette.gd. Individual setters and atomic set_colors(dark, light) update uniforms, reject non-finite/non-opaque colors, and reject updates unless Curtain.is_clear(). No theme registry or presets. The post-process maps the curtain too, so this preserves the existing cycle color lock without duplicating theme state in Curtain. Shader fallback defaults match existing palette. Root viewport only.
## Files
objects/screen_palette.tscn: overlay; shaders/screen_palette.gdshader: mapping; scripts/global/screen_palette.gd: editable colors and validation; scripts/global/curtain.gd: is_clear query; tests/screen_palette.gd: rendered regression. Existing tests/curtain.gd hide the palette only to isolate their original shader pixel assertions.
## Validation
Observe missing-autoload failure, then verify endpoint and threshold-boundary rendered pixels, mutable uniforms/properties, covered-cycle rejection, input passthrough, persistence, resize, and curtain rendering integration. Run existing curtain/menu regressions and strict OpenSpec validation. Do not claim mobile-device verification.
