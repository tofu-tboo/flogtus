Use per-generator int counter and Floating metadata, existing Dock platform references, and a shared collision-floating query. Capture blockers in the Phase 1 collision callback. Rewind RNG state and SearchPath.skip on each retry, removing one eligible floating per exhausted attempt so retries are finite. Clean the grid immediately before queue_free. Filter removed current-path disks by their cached position. Guard debug tip coloring when no floating was placed. Keep the existing single-entry grid and coordinate assumptions. 

## Operating assumptions and user verification
Generation occurs outside the visible window, and frogs die when leaving the screen under the existing game lifecycle. This is why a separate occupied-platform deletion guard is not required for the current generation flow.
The user verified that, with the current main-path construction, deleted blockers are phase2 platforms and the original main path remains reachable. This is a user-verified property of the present algorithm; the implementation selects by collision, spawn order, and protected endpoints rather than an explicit phase tag.

## Continuity policy
The final phase1 platform determines _y_highest, tracker attachment, and the next origin. Higher phase2 platforms remain in _y_highs as collision constraints. preserve-generator-continuity uses the same policy.
