## Why
Resource references and on-disk path casing differ, blocking Linux Godot imports.
## What Changes
Normalize source/resource/addon file and directory paths and their references to lowercase. Preserve .git, generated caches and tool-mandated SKILL.md, GEMINI.md, AGENTS.md and AndroidManifest.xml names. Preserve preceding generator edits.
## Capabilities
### New Capabilities
- `resource-paths`: case-consistent portable resource paths.
## Impact
Godot resources, imports, addons, Kotlin source filenames, tests and documentation path references. No class or plugin identifiers change.
