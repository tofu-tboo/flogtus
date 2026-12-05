## Implementation
- [x] Add stable spawn metadata, shared collision query and immediate reference cleanup.
- [x] Add upward blocker collection, protected latest selection and deterministic retries.
- [x] Restrict highest to Phase 1 and handle zero-placement debug coloring.
- [x] Run headless parser/regression checks and record limits.

Validation: `python3 -m unittest discover -s tests -v` passed. The harness imports the actual MainPathChain and production generator methods into an isolated Godot project and checks retries, order, cleanup, and Phase 1 highest. Latest review: both discovered tests and headless editor loading passed after the lowercase path migration. A bounded main2.tscn run still reported parent-setup add_child() errors and exit resource leaks. The user confirmed off-screen generation and screen-exit frog death, and verified that current deletions affect phase2 platforms while the main path remains reachable; these gameplay observations are user verification, not claims made by the isolated regression fixture.

## Documentation reconciliation
- [x] Reconcile the phase1-only origin policy with preserve-generator-continuity and record operating assumptions, user verification, and current validation limits.
