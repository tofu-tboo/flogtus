## Verification

- Red: `godot --headless --path . --script tests/curtain.gd` failed with the expected missing-autoload assertion before implementation.
- Green: the same command passed with `CURTAIN_TEST_RESULT failures=0`.
- Rendered: `xvfb-run -a godot --path . --rendering-method gl_compatibility --audio-driver Dummy --script tests/curtain.gd` passed with zero failures. Pixel samples verify both palette tones, circular geometry in portrait/landscape, covered corners and complete clearance. Saved frames were visually inspected.
- Curtain regression also checks keyboard/touch/mouse blocking, GUI blocking, input restoration, tone locking, overlap/no-op behavior, scene replacement, resizing and paused transitions.
- `godot --headless --fixed-fps 60 --path . --script tests/main2_menu.gd` passed for default keyboard, `-- --touch` and `-- --no-landing` modes, each with zero failures.
- `python -m unittest discover -s tests -p 'test_*.py'`: 2 tests passed.
- Godot editor import completed; `openspec validate global-radial-curtain --strict` and `git diff --check` passed.
- A rendered main2 startup preview confirmed the Dark opening and input restoration after clearance.
- Independent code review found no required fixes and reran the headless curtain regression successfully.

## Limits

No physical mobile device or exported build was tested. Existing offscreen-tracker UID fallback warnings and menu-test shutdown resource warnings remain; the dedicated curtain tests have no script or resource errors. The input lock covers the root viewport and restores the state captured at the start of its cycle; it does not coordinate future independent input-lock owners.
