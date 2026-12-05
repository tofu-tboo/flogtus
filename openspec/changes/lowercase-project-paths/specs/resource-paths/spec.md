## ADDED Requirements
### Requirement: Case-consistent resource paths
Project sources and resources SHALL use lowercase file and directory names except externally mandated filenames. References SHALL match the resulting paths without changing identifiers.
#### Scenario: Linux import
- **WHEN** Godot loads a project resource on a case-sensitive filesystem
- **THEN** its res:// path resolves to an existing path with matching casing
### Requirement: Preserve data
Renaming SHALL preserve resource UIDs, binary contents and existing source edits and SHALL reject case-fold collisions before mutation.
#### Scenario: Previous generator work
- **WHEN** scripts is renamed to scripts
- **THEN** existing uncommitted generator edits remain in the renamed files
