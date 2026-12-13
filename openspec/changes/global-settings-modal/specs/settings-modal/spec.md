## ADDED Requirements
### Requirement: Lotus panel presentation
Main2 title SHALL use rounded_panel_light.png with dark, vertically centered text and equal top/bottom padding. The modal SHALL use lotus_panel_light.png. Both SHALL retain 16px nine-slice corners and fit 180x320. The input-catching overlay SHALL remain untinted.
#### Scenario: Open main2 settings
- **WHEN** the settings button is activated
- **THEN** the global lotus-framed modal appears above the still-present menu at canvas layer 100 and below the curtain at 1000
### Requirement: Modal input and lifetime
The modal SHALL remain available across scene replacement, process while paused, pause underlying game input/progression while open and restore the previously existing pause state on close. Repeated opens SHALL be harmless. Opens during curtain coverage SHALL fail. Close, Escape and device Back SHALL dismiss the modal; the license subview Back SHALL return to settings.
#### Scenario: Open over an already paused game
- **WHEN** settings is opened and closed while the game was paused
- **THEN** the game remains paused afterward
### Requirement: Independent persistent preferences
The modal SHALL expose separate effect/music volume, vibration on/off, theme selection and decorative effects on/off. Audio SHALL use Effect/BGM buses without muting Master. Values SHALL apply immediately and persist on close, restore on next launch, and reject invalid saved values safely. A save failure SHALL be visible without dismissing the modal.
#### Scenario: Change music without changing effects
- **WHEN** music volume is changed
- **THEN** only BGM bus volume changes and the selection is restored after save/load
### Requirement: Guarded themes and haptics
Theme colors SHALL remain owned by ScreenPalette, initially offering Forest and Reverse. Saved themes SHALL apply before startup reveal. Later changes SHALL respect the fully-clear curtain lock. Mobile jump haptics SHALL be requested only when vibration is enabled.
#### Scenario: Reopen settings
- **WHEN** the player reopens settings
- **THEN** controls reflect the current values and the supplied font license remains accessible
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
The Light modal SHALL use dark text, sliders, toggles and scroll indicators. Modal buttons, including toggles, SHALL not accept focus.
#### Scenario: Open and interact with the Light modal
- **WHEN** the player opens settings and operates its buttons
- **THEN** controls remain legible against the Light panel and buttons show no focus decoration
