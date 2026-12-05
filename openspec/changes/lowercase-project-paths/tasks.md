- [x] Audit tracked names and case-fold collisions.
- [x] Update references and rename source/resource paths.
- [x] Verify resource links and Godot imports; run generator regression.

Validation: two unittest cases passed (production Godot generation regression and resource/path audit). Second full headless editor import completed with no resource or script errors. Main scene loaded and exited after 10 headless frames; existing offscreen_tracker script UID mismatch warnings remain and use the valid lowercase fallback path. Binary assets and script UIDs were preserved. Android packaging was not executed. Canonical AndroidManifest.xml, SKILL.md, GEMINI.md and AGENTS.md names remain by contract.
