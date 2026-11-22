## ADDED Requirements
### Requirement: Preserve cross-session obstacles
The generator SHALL retain previous and newly generated platforms whose centers are within the checkpoint-relative continuity band, including all platforms capable of colliding with next-session candidates under the configured radius and gap limits.
#### Scenario: Previous filler lies below the old window cutoff
- **WHEN** a prior filler remains within the continuity band below the next origin
- **THEN** it remains in the collision grid and prevents overlapping placement
#### Scenario: Older platform remains relevant
- **WHEN** a retained platform is still in the next checkpoint band after another session
- **THEN** it is carried forward without duplicate entries
### Requirement: Collect from phase results
The generator SHALL use the last main-path disk as the collection checkpoint, stop reverse main-path traversal beyond the band, and skip individual out-of-band phase2 results without ending traversal.
#### Scenario: Unsorted phase2 output
- **WHEN** an out-of-band filler precedes an in-band filler
- **THEN** the in-band filler is still retained
#### Scenario: Highest platform belongs to phase2
- **WHEN** a retained filler is above the main-path endpoint
- **THEN** it becomes _y_highest and the tracker target
### Requirement: Return placed filler platforms
PairGapFiller SHALL return only successfully placed platforms in placement order, including an empty array when none are placed.
#### Scenario: No filler succeeds
- **WHEN** all pairs are skipped or fail placement
- **THEN** the returned platform array is empty
