shader_type canvas_item;
render_mode unshaded;

uniform vec4 dark_color : source_color = vec4(0.184314, 0.243137, 0.203922, 1.0);
uniform vec4 light_color : source_color = vec4(1.0, 0.992157, 0.976471, 1.0);
uniform bool use_light = true;
uniform float progress : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 offset_px = (SCREEN_UV - vec2(0.5)) / SCREEN_PIXEL_SIZE;
	float radius_px = length(vec2(0.5) / SCREEN_PIXEL_SIZE) * progress;
	float coverage = smoothstep(radius_px - 0.75, radius_px + 0.75, length(offset_px));
	if (progress <= 0.0) {
		coverage = 1.0;
	} else if (progress >= 1.0) {
		coverage = 0.0;
	}
	vec4 tone = use_light ? light_color : dark_color;
	COLOR = vec4(tone.rgb, coverage);
}
