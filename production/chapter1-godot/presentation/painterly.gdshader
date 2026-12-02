shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec4 tint : source_color = vec4(0.55,0.53,0.49,1.0);
uniform float brush_scale = 6.0;
uniform float worn = 0.25;
uniform float metal = 0.0;
uniform float rough = 0.84;
uniform bool vertex_palette = false;
varying vec3 position_ws;
varying vec3 normal_ws;
void vertex(){
	position_ws=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	normal_ws=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
float hash(vec3 p) {
	p=fract(p*0.3183099+vec3(0.11,0.27,0.37))*19.19;
	return fract(p.x*p.y*p.z*(p.x+p.y+p.z));
}
float n(vec3 p) {
	vec3 i=floor(p), f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(mix(hash(i),hash(i+vec3(1,0,0)),f.x),mix(hash(i+vec3(0,1,0)),hash(i+vec3(1,1,0)),f.x),f.y),
		mix(mix(hash(i+vec3(0,0,1)),hash(i+vec3(1,0,1)),f.x),mix(hash(i+vec3(0,1,1)),hash(i+vec3(1,1,1)),f.x),f.y),f.z);
}
void fragment(){
	vec3 p=position_ws * brush_scale;
	float broad=n(p*0.28);
	float marks=n(p*vec3(1.30,0.48,1.65)+vec3(11.1,2.8,0.0));
	float grain=n(p*2.3);
	float tone=mix(broad,marks,0.42)*0.79+grain*0.21;
	float stroke=smoothstep(0.25,0.72,tone);
	vec3 base=vertex_palette?COLOR.rgb:tint.rgb;
	vec3 cool=vec3(0.77,0.86,0.98);
	vec3 warm=vec3(1.17,1.08,0.89);
	ALBEDO=base*mix(cool,warm,stroke)*(1.0+worn*(2.0*tone-1.0));
	ROUGHNESS=clamp(rough-0.18*stroke,0.22,1.0);
	METALLIC=metal;
	AO=mix(0.78,1.0,stroke);
	AO_LIGHT_AFFECT=0.15;
}
