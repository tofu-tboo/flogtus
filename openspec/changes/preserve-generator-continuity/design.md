# Design
## Context
MainPathChain returns disks in strictly decreasing y order. PairGapFiller results are not y sorted. The existing grid scan and window-top reinsertion filter lose nearby obstacles.
## Goals / Non-Goals
Preserve collision obstacles across sessions without scanning empty grid cells. Do not alter placement geometry, jitter, or Guideliner direction handling.
## Decisions
Use main_path_disks.back() as the collection checkpoint. A next-session filler is at most BOT_EXTRA = 2*MAX_R + MAX_GAP below its origin; collision reach adds 2*MAX_R + MIN_GAP. Retain centers through checkpoint.y + 200 with current constants. Select the actual highest among retained platforms; this is at or above the checkpoint and remains the tracker and next-origin target. Traverse the main suffix with break, filler results with continue, and retain relevant older platforms without duplication. Resolve main disk platforms by direct grid lookup, not a grid scan. Rebuild grid bounds per generation to include the actual origin plus retention depth, accounting for tracker polling overshoot. The selected highest y never exceeds the checkpoint y, making this checkpoint-relative bound conservative for the next generation.
## Risks / Trade-offs
Retains some extra platforms to avoid an additional highest-dependent filtering pass. Phase2 scans its result array fully because it is unsorted. Existing project resource casing prevents normal Linux startup; use isolated Godot checks on actual production method bodies and report that limitation.
## Validation
Check unsorted phase2 candidates, a higher phase2 endpoint, main-path boundary equality, retained older obstacles across multiple sessions, and collision checks near the lower bound. Run Godot syntax checks in the isolated fixture and diff/spec validation.

## Verification results
- `PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s tests -v`: passed. Runs actual production generate/collection/grid/collision methods and full PairGapFiller in an isolated Godot project. Minimal platform and phase fixtures avoid unrelated game assets; this is not a full game run.
- Covers empty and successful filler results, unsorted phase2 results, exact boundary inclusion, previous-platform carryover and pruning, duplicate prevention, highest selection, collision rejection, initial/follow-up generate calls, tracker target, and grid coverage after polling overshoot.
- `git diff --check` and `openspec validate preserve-generator-continuity --strict`: passed.
- Full project headless editor validation still reports pre-existing lowercase `res://scripts/...` and `res://objects/...` file-not-found errors on Linux, despite editor exit code 0. Actual gameplay remains unverified. Paths were not changed in this work.

## Task boundary cleanup
PairGapFiller obtains nearby Disk entries through generator.get_nearby_disks(vpos, radius), preserving the previous inclusive rectangular cell range and iteration order. The query includes the candidate's own disk if present; the filler keeps its existing self-position exclusion. Gap and above/below classification remain in PairGapFiller. Collision early-exit traversal is unchanged to avoid introducing array allocation there. No behavior requirement changes.
