shader_type spatial;
render_mode diffuse_burley, cull_disabled;
varying vec3 pos;
void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
void fragment(){
	vec2 p=pos.xz;
	float a=sin(dot(p,vec2(0.64,1.03))+TIME*0.31);
	float b=sin(dot(p,vec2(-1.27,0.39))-TIME*0.42);
	float c=sin(2.82*p.x+0.33*p.y+TIME*0.37+a);
	float ripple=(a*0.47+b*0.35+c*0.18)*0.5+0.5;
	ALBEDO=mix(vec3(0.026,0.103,0.13),vec3(0.12,0.33,0.32),ripple);
	EMISSION=vec3(0.01,0.03,0.033)+vec3(0.031,0.068,0.056)*smoothstep(0.83,1.0,ripple);
	ROUGHNESS=0.26+0.20*ripple;
	METALLIC=0.35;
}
