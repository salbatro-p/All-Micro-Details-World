shader_type canvas_item;
void fragment() {
	vec2 p = abs(UV * 2.0 - 1.0);
	float edge = smoothstep(0.66, 1.0, max(p.x, p.y));
	COLOR = vec4(COLOR.rgb, COLOR.a * edge * edge);
}
