## Purpose
Provide a persistent full-screen curtain for startup reveals and future transitions, with consistent tone and input behavior across each covered cycle.

## ADDED Requirements
### Requirement: Startup radial reveal
The game SHALL start under a light curtain and reveal the screen through a circle expanding from its center. The revealed circle SHALL remain circular across portrait, landscape and resized viewports, and fully revealed corners SHALL be clear.
#### Scenario: Launch the game
- **WHEN** the game opens
- **THEN** the light curtain reveals the scene from the center and ends fully clear
#### Scenario: Resize the window
- **WHEN** the viewport aspect ratio changes
- **THEN** the curtain continues covering the full viewport and its opening remains circular

### Requirement: Awaitable bidirectional transitions
Callers SHALL be able to await revealing and covering the screen. Completion SHALL mean the requested endpoint is reached. Requests during an active animation SHALL return failure without interrupting it; a request for an already-reached endpoint SHALL succeed without changing state.
#### Scenario: Cover and reveal
- **WHEN** a caller covers the screen and then reveals it
- **THEN** the circular opening contracts to full coverage, then expands to full clearance
#### Scenario: Overlapping requests
- **WHEN** a transition is requested while another animation is running
- **THEN** the new request fails and the running transition continues unchanged

### Requirement: Locked dark and light tones
The curtain SHALL provide existing-palette dark and light defaults for future theming, with light as the initial tone. A tone change SHALL succeed only when the curtain is fully clear and not animating, preserving the same tone from covering through the next full reveal.
#### Scenario: Try to recolor a covered cycle
- **WHEN** a caller changes tone while closing, fully covered or opening
- **THEN** the request fails and the current tone remains unchanged
#### Scenario: Change tone while clear
- **WHEN** the curtain is fully clear
- **THEN** a valid dark/light selection succeeds and is used for the next cover/reveal cycle

### Requirement: Input is blocked until fully revealed
Touch, mouse and keyboard input SHALL not reach the game while the curtain is covered or animating. Full reveal SHALL restore the viewport's previous input-disabled state without pausing background game updates.
#### Scenario: Input during a transition
- **WHEN** the player sends touch or keyboard events while the curtain is not fully clear
- **THEN** gameplay and GUI input callbacks do not receive them
#### Scenario: Existing input lock
- **WHEN** another input lock was already active before covering
- **THEN** full reveal preserves that existing lock

### Requirement: Persistent top-level overlay
The curtain SHALL be globally available across scene changes and render above the current game's UI using a canvas layer of 1000, leaving a wide ordering gap above existing layers.
#### Scenario: Scene changes while covered
- **WHEN** the current scene is replaced
- **THEN** the curtain remains present with its current coverage and tone
