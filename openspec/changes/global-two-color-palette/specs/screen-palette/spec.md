## ADDED Requirements
### Requirement: Persistent full-screen palette
The game SHALL provide a global Node with a full-rect overlay at CanvasLayer 10000, above the curtain. The overlay SHALL survive scene replacement, track viewport resizing and pass input through.
#### Scenario: Resize or replace the scene
- **WHEN** the viewport resizes or the current scene changes
- **THEN** the palette remains present and covers the whole viewport without blocking input
### Requirement: Editable theme endpoints
The script SHALL expose editable dark_color and light_color and synchronize them with identically named shader uniforms. Both SHALL default to the existing palette. Updates SHALL reject non-finite or non-opaque colors.
#### Scenario: Apply a theme while clear
- **WHEN** valid colors are assigned while the curtain is fully clear
- **THEN** the shader immediately uses those colors for the dark and light endpoints
### Requirement: Exactly two output colors
The shader SHALL classify source brightness using Rec.709 luminance and a threshold of 0.5. Pixels below threshold SHALL output dark_color; all others SHALL output light_color, without interpolation.
#### Scenario: Render source brightness levels
- **WHEN** pixels below and above the brightness threshold are rendered
- **THEN** the output contains only the selected dark and light colors
### Requirement: Preserve curtain cycle colors
Theme changes SHALL be rejected while the curtain is closing, covered or opening.
#### Scenario: Change palette during coverage
- **WHEN** a caller changes theme colors before full clearance
- **THEN** the palette and rendered curtain color remain unchanged
