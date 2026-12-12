shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec4 dark_color : source_color = vec4(0.184314, 0.243137, 0.203922, 1.0);
uniform vec4 light_color : source_color = vec4(1.0, 0.992157, 0.976471, 1.0);

void fragment() {
	vec3 source = texture(screen_texture, SCREEN_UV).rgb;
	float brightness = dot(source, vec3(0.2126, 0.7152, 0.0722));
	COLOR = brightness < 0.5 ? dark_color : light_color;
}
