## Purpose
Provide the main2 title menu and its transition into the flowing-leaf game without requiring a separate gameplay scene.

## ADDED Requirements
### Requirement: Generation starts with the game
The menu SHALL show the title at the top and start leaf generation above the visible viewport and downward flow as soon as main2 opens, without a title-only camera delay. Leaves SHALL continue flowing while the menu is open.
#### Scenario: Open main2
- **WHEN** main2 opens
- **THEN** the title is visible, no frog exists, and generation and downward flow are already active, with no platforms initially placed inside the viewport

### Requirement: Retained menu actions
The menu SHALL provide Play, How to Play, Settings and Exit in a vertical arrangement, without Leaderboard. Help SHALL allow returning from the secondary page; Settings SHALL open the global modal above the retained menu and allow returning to the menu, and Exit SHALL close the game.
#### Scenario: Open help or settings
- **WHEN** the player opens Help or Settings
- **THEN** Help offers Back and Settings offers a modal Close action, both returning to the main menu

### Requirement: Licensed pixel typography
Main2 SHALL use Press Start 2P, bundle its copyright and SIL OFL 1.1 text, and make that notice accessible from Settings.
#### Scenario: Inspect typography and notice
- **WHEN** the player opens main2 and its font notice
- **THEN** title and menu use the selected font without clipping and the supplied license is readable

### Requirement: Platforms are born outside the viewport
Every newly generated platform SHALL be fully above the visible viewport, including its rotated visual bounds. Follow-up batches SHALL be generated before they enter the view, and generation SHALL continue independently of Play.
#### Scenario: Initial and subsequent batches
- **WHEN** the generator places any new platform during the menu or gameplay
- **THEN** its visual bounds are outside the viewport and it enters only by flowing downward
#### Scenario: Play does not stop regeneration
- **WHEN** the player starts the game and the existing batch flows down
- **THEN** subsequent generation batches continue above the viewport

### Requirement: Play starts with an offscreen frog
Play SHALL hide the menu, prepare exactly one hidden inactive frog below the viewport, then activate it and bring it onto an existing moving leaf before enabling gameplay input. Initialization SHALL NOT flash the frog or its offscreen indicators on screen.
#### Scenario: Repeated immediate Play
- **WHEN** Play is activated repeatedly immediately after opening main2
- **THEN** only one frog is created and becomes controllable after landing

#### Scenario: Play before a landing leaf arrives
- **WHEN** Play is pressed while generation is running but no safe visible landing leaf exists yet
- **THEN** the entry request waits for a leaf to flow into view and then completes once, without stopping generation

#### Scenario: Hidden offscreen preparation
- **WHEN** Play creates the frog
- **THEN** the frog is hidden and inactive until its offscreen world position has been assigned, and its indicators start hidden until updated

#### Scenario: Existing game scene compatibility
- **WHEN** the legacy scene creates its frog
- **THEN** its existing asleep-on-platform startup remains the default

### Requirement: Gameplay touch covers the visible viewport
Gameplay touch controls SHALL cover the entire visible viewport, including after a viewport resize. Charging and releasing a jump SHALL work through touch and the existing keyboard action after entry, and SHALL remain disabled during entry.
#### Scenario: Touch at the right side of a wide viewport
- **WHEN** the frog has landed and the player holds and releases a touch near the right edge of a viewport wider than 180 logical pixels
- **THEN** the frog charges and jumps as it does with the keyboard action
#### Scenario: Resize during gameplay
- **WHEN** the viewport dimensions change while gameplay controls are active
- **THEN** the full new viewport remains touchable

### Requirement: Camera-free gameplay coordinates
Main2 SHALL display gameplay without a camera transform. The world origin SHALL align with the viewport origin, and initial leaf generation, frog entry and death effects SHALL remain at their visible world positions.
#### Scenario: Start without a camera
- **WHEN** main2 opens and Play runs
- **THEN** the scene has no gameplay camera, leaves flow inside the visible positive-Y world and the frog enters from below the visible viewport
#### Scenario: Death effect center
- **WHEN** the frog drowns in the base portrait viewport
- **THEN** the wave is centered at the frog's visible death position

### Requirement: Light menu button states
The four main menu actions SHALL use the light button textures with dark text. Normal and hover states SHALL use btn_up_light; pressed and hover-pressed states SHALL use btn_down_light, driven by native mouse and touch button handling. Main menu buttons SHALL have focus disabled, a minimum height of 36 logical pixels, unchanged dark text across interactive states, and the extracted dark triangle play_icon.png on Play.
#### Scenario: Press and release a menu button
- **WHEN** a player presses a main menu button
- **THEN** it displays the Down texture while held and returns to Up when released or cancelled
