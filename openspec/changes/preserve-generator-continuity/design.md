# Design
## Context
MainPathChain returns disks in strictly decreasing y order. PairGapFiller results are not y sorted. Window-top filtering omitted prior phase2 obstacles.
## Decisions
Use main_path_disks.back() as the collection checkpoint and existing BOT_EXTRA (120) as the retention depth. Traverse the main suffix with break and filler results with continue. Resolve main platforms by direct grid lookup. Select _y_highest from current phase results only, retaining Guideliner end_dir and generate(init).
Initialize the grid once in _ready using its original fixed window bounds and BOT_EXTRA. Reinsert prior _y_highs for collision checks during the next generation, then replace them with the new results. Keep the grid offset fixed; moving platforms map to different rows. Do not retain or reconsider previous highs during result collection.
PairGapFiller queries generator.get_nearby_disks(vpos, radius); cell traversal remains in the generator and gap/direction calculations remain in the filler. Preserve inclusive cell ranges and iteration order.
## Validation
Run `PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s tests -v` to execute production generation/collection/query/collision methods and PairGapFiller in isolated Godot fixtures. Check 120-unit boundary, unsorted filler results, exclusion of previous-only platforms, grid identity reuse, and tracker selection.
Full game validation remains limited by existing lowercase res://scripts and res://objects resource paths on Linux. The fixture does not prove gameplay collision freedom or performance.
