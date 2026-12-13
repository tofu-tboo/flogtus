## ADDED Requirements
### Requirement: Lotus panel presentation
Main2 title SHALL use rounded_panel_light.png with dark, vertically centered text and equal top/bottom padding. The modal SHALL use the Dark lotus_panel.png. Both SHALL retain 16px nine-slice corners and fit 180x320. The input-catching overlay SHALL remain untinted.
#### Scenario: Open main2 settings
- **WHEN** the settings button is activated
- **THEN** the global lotus-framed modal appears above the still-present menu at canvas layer 100 and below the curtain at 1000
### Requirement: Modal input and lifetime
The modal SHALL remain available across scene replacement, process while paused, pause underlying game input/progression while open and restore the previously existing pause state on close. Repeated opens SHALL be harmless. Opens during curtain coverage SHALL fail. Close, Escape and device Back SHALL dismiss the modal; the credits view Back SHALL return to settings.
#### Scenario: Open over an already paused game
- **WHEN** settings is opened and closed while the game was paused
- **THEN** the game remains paused afterward
### Requirement: Independent persistent preferences
The modal SHALL expose separate effect/music volume, vibration on/off, theme selection and decorative effects on/off. Audio SHALL use Effect/BGM buses without muting Master. Values SHALL apply immediately and persist on close, restore on next launch, and reject invalid saved values safely. A save failure SHALL be visible without dismissing the modal.
#### Scenario: Change music without changing effects
- **WHEN** music volume is changed
- **THEN** only BGM bus volume changes and the selection is restored after save/load
### Requirement: Guarded themes and haptics
Theme colors SHALL remain owned by ScreenPalette, offering Default, Reverse, Jungle, Autumn, Rainy, Blossom and Retro in that order. Saved themes SHALL apply before startup reveal. Later changes SHALL respect the fully-clear curtain lock. Mobile jump haptics SHALL be requested only when vibration is enabled.
#### Scenario: Reopen settings
- **WHEN** the player reopens settings
- **THEN** controls reflect the current values; font notices are accessible through the separate main-menu Credits modal
### Requirement: Global optional decorative effects
VisualEffects SHALL own optional decorative motion and offer global enabled state and shader-global effects_enabled. Disabling SHALL immediately stop active decorative tweens and restore their target properties. Target destruction and overlapping slosh requests SHALL clean up safely. Essential jump/entry motion, water waves, palette and curtain SHALL remain operational independently.
#### Scenario: Disable during leaf slosh
- **WHEN** decorative effects is switched off while a leaf is scaling
- **THEN** the slosh stops, original scale is restored and subsequent slosh requests do not animate

### Requirement: Audio-tapered volume sliders
The effect and music sliders SHALL map equal travel distances to equal decibel changes over -60 to 0 dB, with the minimum position producing exact silence and the maximum preserving unity gain. The stored 0..1 linear gain format SHALL remain compatible with existing saved preferences. Updating one bus SHALL not alter another bus or Master.
#### Scenario: Adjust through the range
- **WHEN** either slider is moved through -45, -30 and -15 dB
- **THEN** each step increases its bus gain by 15 dB, the minimum mutes it exactly, and maximum restores 0 dB
#### Scenario: Reopen saved preferences
- **WHEN** the modal loads an existing linear-gain preference
- **THEN** it displays the corresponding dB position without changing the saved gain or applying the conversion twice

### Requirement: Modal control palette and focus
The Dark modal SHALL use light body text at size 7, sliders, toggles and scroll indicators, with a horizontally centered Light header panel straddling the modal top edge by half its height. Its dark text SHALL have generous symmetric padding. The header SHALL stay outside the scrollable body, whose top spacing SHALL prevent overlap. The separate Credits modal SHALL reuse the same header appearance. Header text SHALL retain size 10. Modal buttons, including toggles, SHALL not accept focus.
#### Scenario: Open and interact with the Dark modal
- **WHEN** the player opens settings and operates its buttons
- **THEN** controls remain legible against the Dark panel and buttons show no focus decoration

### Requirement: Directional modal transitions
The modal SHALL enter from above with ease-out and exit below with ease-in. Transitions SHALL block controls and Back, work while paused/effects-disabled and on resize, and reject overlaps without interrupting. Awaited completion SHALL mean a settled endpoint; existing endpoints SHALL be successful no-ops. Closing SHALL restore pause/Back policy only after hiding.
#### Scenario: Open and close
- **WHEN** settings opens and subsequently closes
- **THEN** it enters from above and exits downward, keeping underlying input paused until exit finishes
#### Scenario: Input or overlapping calls during a tween
- **WHEN** the player presses controls or Back, or a caller requests another transition during a tween
- **THEN** input has no effect and the overlapping transition is rejected

### Requirement: Game-themed slider and toggle graphics
Grabbers SHALL progress through the sheet's three smallest lotus frames over equal thirds of slider travel, smallest at the left, with fixed 28x28 bounds. Filled tracks SHALL be rounded solid 4px lines; unfilled tracks SHALL be rounded dashed lines. Toggle ON/OFF SHALL show open/closed eyes on the same frog face. Native control behavior and base modal fit SHALL be preserved.
#### Scenario: Adjust controls
- **WHEN** the player moves a slider and toggles a setting
- **THEN** the lotus follows the value, the solid/dashed segments show filled/unfilled travel, and the frog eyes reflect the toggle state

### Requirement: Outside press dismissal
A left mouse press or touch press outside both the modal body and its protruding header SHALL dismiss the entire modal through its existing exit transition. The press SHALL be consumed so it cannot activate underlying UI. Inside presses and pointer movement SHALL not dismiss it; presses during a transition SHALL remain blocked.
#### Scenario: Tap outside settings
- **WHEN** the player taps outside the settled modal
- **THEN** the modal exits downward and only afterward restores the prior pause state
#### Scenario: Tap the protruding heading
- **WHEN** the player taps the heading above the modal body
- **THEN** the modal stays open

### Requirement: Final theme control and readable presets
Theme SHALL be the final settings-list item before Close. The existing Default/Reverse indices 0/1 SHALL stay compatible; additional presets SHALL persist and restore before startup reveal. The added palettes SHALL use low-saturation matched dark/light pairs with at least 4.5:1 calculated contrast. All theme changes SHALL retain the curtain-cycle lock.
#### Scenario: Cycle themes
- **WHEN** the player repeatedly activates the final theme control
- **THEN** all seven presets appear in order, Retro wraps to Default, and existing settings remain usable

Jungle SHALL use a slightly more saturated green and yellow-green pair. The former Retro sepia palette SHALL become Autumn at its existing index; new Retro SHALL use purple ink and warm cream. Blossom SHALL use a brighter, pinker dark endpoint.

### Requirement: Textured button press feedback
Buttons using the shared light up/down theme SHALL move their label down two viewport pixels while pressed and restore it on release, without changing layout size or font color. Close SHALL be narrower, horizontally centered and taller, and remain fully visible in the 180x320 settings view.

#### Scenario: Press and release a textured button
- **WHEN** a main-menu button or modal Close is pressed and released
- **THEN** its label moves down two pixels only during the press and returns on release

### Requirement: Dedicated main-menu credits
Main2 SHALL offer Credits between Settings and Exit using the shared button theme, fitting 180x320. Settings SHALL remove its font-license UI. A separate Credits modal SHALL show Press Start 2P attribution and the complete packaged OFL 1.1 notice, without MIT notices. Credits SHALL reuse modal presentation, pause restoration, curtain guard and input behavior without modifying preferences.

#### Scenario: Read credits and return
- **WHEN** the player selects Credits from the menu
- **THEN** the paused menu remains behind a scrollable Credits modal with complete notices, and Close, Back or an outside press restores the menu after the exit transition

The Credits view SHALL visually distinguish section headings and attribution from the full license text using different font sizes. Its scroll handle SHALL use square pixel-style shapes without SVG artwork. Close SHALL remain anchored below the scroll viewport while the credits text occupies the expanded scroll area.

The Credits scroll viewport SHALL keep its pixel-style vertical scrollbar visible and support touch dragging with a short gesture deadzone.
