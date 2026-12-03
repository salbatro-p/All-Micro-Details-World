shader_type spatial;
render_mode blend_mix,depth_draw_never,cull_disabled;
uniform float basin_time=0.0;
uniform float tide=0.0;
varying vec3 surface_point;
void vertex(){
	surface_point=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
void fragment(){
	float a=sin(surface_point.x*3.8+surface_point.z*5.9+basin_time*3.3);
	float b=sin(surface_point.x*8.14-surface_point.z*3.7-basin_time*2.1);
	float ripple=a*.54+b*.46;
	float lapping=clamp(abs(UV.y-.5)*2.0+(a+b)*.018,0.,1.);
	float foam=smoothstep(.92,1.0,lapping)*smoothstep(.02,.96,ripple);
	vec3 deep=vec3(.12,.30,.36);
	vec3 shoal=vec3(.27,.53,.55);
	ALBEDO=mix(mix(deep,shoal,.16+lapping*.49+(.5+.5*ripple)*.13),vec3(.75,.86,.77),foam*.74);
	ROUGHNESS=.34+ripple*.08;
	METALLIC=.15;
	NORMAL_MAP=vec3(.5+a*.11,.5+b*.10,.98);
	ALPHA=.73+foam*.16;
}