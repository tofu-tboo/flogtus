## Why
The game needs one global owner for its editable dark/light theme colors, applied consistently to the full rendered screen including the curtain.
## What Changes
- Add a full-rect screen-palette autoload at CanvasLayer 10000.
- Expose dark_color and light_color on its script and synchronize shader uniforms.
- Quantize screen luminance to exactly two palette colors and preserve curtain-cycle color locking.
## Capabilities
### New Capabilities
- `screen-palette`: Global editable two-endpoint screen color mapping.
### Modified Capabilities
None.
## Impact
New palette script, shader, scene and tests; project autoload registration; a read-only curtain clearance query; existing curtain render tests must isolate the curtain shader from post-processing.
