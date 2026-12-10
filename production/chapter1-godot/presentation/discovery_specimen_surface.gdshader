shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform float material_roughness=0.72;
uniform float mineral_metal=0.0;
uniform float layer_strength=0.0;
uniform float micro_scale=44.0;
varying vec3 object_position;
varying vec4 specimen_color;

float hash31(vec3 p){
	p=fract(p*0.1031);
	p+=dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}
float noise3(vec3 p){
	vec3 i=floor(p), f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(mix(hash31(i),hash31(i+vec3(1,0,0)),f.x),mix(hash31(i+vec3(0,1,0)),hash31(i+vec3(1,1,0)),f.x),f.y),
	mix(mix(hash31(i+vec3(0,0,1)),hash31(i+vec3(1,0,1)),f.x),mix(hash31(i+vec3(0,1,1)),hash31(i+vec3(1,1,1)),f.x),f.y),f.z);
}
void vertex(){
	object_position=VERTEX;
	specimen_color=COLOR;
}
void fragment(){
	float macro=noise3(object_position*7.0);
	float grain=noise3(object_position*micro_scale);
	float pores=noise3(object_position*micro_scale*2.4);
	float vein=sin(object_position.y*34.0+macro*5.4+object_position.x*3.0)*.5+.5;
	float strata=mix(1.0,mix(.70,1.20,smoothstep(.25,.76,vein)),layer_strength);
	vec3 c=specimen_color.rgb*(.80+.32*macro+.16*grain)*strata;
	c*=1.0-.16*smoothstep(.78,.96,pores);
	ALBEDO=clamp(c,vec3(0.0),vec3(1.0));
	METALLIC=mineral_metal*(.55+.45*smoothstep(.45,.83,macro));
	ROUGHNESS=clamp(material_roughness+(grain-.5)*.23,.18,.99);
	SPECULAR=.43;
}
