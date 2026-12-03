shader_type spatial;

uniform vec4 tone : source_color = vec4(0.38, 0.42, 0.35, 1.0);
uniform float salt = 0.0;
varying vec3 point;

void vertex() {
	point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float hash12(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float grain(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash12(i), hash12(i + vec2(1.0, 0.0)), f.x),
		mix(hash12(i + vec2(0.0, 1.0)), hash12(i + vec2(1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = vec2(point.x + point.y * 0.32, point.z + point.y * 0.88);
	float wash = grain(p * 0.53) * 0.58 + grain(p * vec2(2.7, 1.5)) * 0.30 + grain(p * 13.0) * 0.12;
	float edges = smoothstep(0.56, 0.73, grain(p * vec2(8.0, 2.1)));
	float strand = 1.0 - smoothstep(1.96, 2.44, abs(point.z));
	vec3 stone = tone.rgb * (0.81 + wash * 0.36 + edges * 0.049);
	stone = mix(stone, stone * vec3(0.72, 0.89, 0.94), strand * (0.35 + salt * 0.45));
	ALBEDO = stone;
	ROUGHNESS = mix(0.93, 0.51, strand);
}