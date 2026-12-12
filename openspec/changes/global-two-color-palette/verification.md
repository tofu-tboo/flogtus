## Validation
- Before implementation, tests/screen_palette.gd failed with the expected missing ScreenPalette autoload assertion.
- Headless palette regression passed with zero failures.
- GL Compatibility rendered palette regression passed with zero failures: source brightness 0, 0.49, 0.51 and 1 produces the exact selected endpoint within framebuffer quantization tolerance at portrait/landscape corners and center. Tests cover editable uniforms, invalid-color rejection, curtain coverage locking, full-rect resizing, source-layer removal and theme mapping of the curtain itself.
- The same rendered palette regression also passed with the project Mobile Vulkan renderer (software llvmpipe), zero failures.
- Independent code review found no concrete correctness issues.
- Existing curtain regression passed headless and rendered, with palette hidden only in that test to isolate original curtain geometry/color assertions.
- Existing touch-menu integration passed with zero failures, exercising real menu input through the new overlay.
- Actual main2 startup and clear screenshots were rendered and visually inspected.
- Strict OpenSpec validation and git diff --check passed.

## Limits
Physical mobile devices and exported builds were not tested. Existing menu-test UID fallback and shutdown resource warnings remain. Binary thresholding deliberately removes intermediate shading and antialiasing, as requested. The screen palette is the final screen-reading pass for the current root viewport; additional post-processing would need deliberate back-buffer ordering.
