shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D grain_map : repeat_enable, filter_linear_mipmap;
uniform sampler2D structure_map : repeat_enable, filter_linear_mipmap;
uniform sampler2D paint_color : source_color, repeat_disable, filter_linear_mipmap;
uniform sampler2D paint_data : repeat_disable, filter_linear_mipmap;
uniform bool has_painted = false;
uniform bool leaf_surface = true;
uniform float base_roughness = 0.65;
uniform float wax = 0.12;
uniform float vein_strength = 0.45;
uniform float fiber_strength = 0.3;
uniform float relief_strength = 0.004;
varying vec3 object_position;
varying vec4 plant_color;

vec3 perturb(vec3 n,vec3 p,float h,float strength){
	vec3 sx=dFdx(p),sy=dFdy(p);
	vec3 r1=cross(sy,n),r2=cross(n,sx);
	float det=dot(sx,r1);
	vec3 g=(r1*dFdx(h)+r2*dFdy(h))*sign(det)/max(abs(det),0.00000001);
	return normalize(n-g*(strength/max(1.0,length(g)*strength*2.0)));
}
void vertex(){
	object_position=VERTEX;
	plant_color=COLOR;
}
void fragment(){
	vec2 uv=UV;
	float noise=texture(grain_map,uv*vec2(2.0,5.0)).r;
	float cross_noise=texture(structure_map,uv*vec2(1.3,2.7)+vec2(0.23,0.41)).r;
	float center=abs(uv.x-0.5);
	float midrib=(1.0-smoothstep(0.006,0.045,center))*smoothstep(0.0,0.08,uv.y);
	float branches=(1.0-smoothstep(0.05,0.19,abs(sin((uv.y-center*0.68)*48.0))))*smoothstep(0.02,0.13,center);
	float vein=(midrib*0.65+branches*0.35)*vein_strength;
	float fibers=texture(grain_map,object_position.xz*vec2(6.0,6.0)+vec2(object_position.y*0.28,object_position.y*1.5)).r;
	float detail=leaf_surface?noise:fibers;
	vec3 c=plant_color.rgb*(0.85+0.20*detail+0.12*cross_noise);
	if(leaf_surface){c=mix(c,c*vec3(1.15,1.17,0.92),vein);c*=1.0-0.08*smoothstep(0.42,0.50,center);}
	else {c*=1.0+fiber_strength*(fibers-0.5)*0.32;}
	float h=leaf_surface?detail*0.45+vein*0.55:fibers*fiber_strength;
	vec3 authored=vec3(0.5,base_roughness,0.0);
	if(has_painted && leaf_surface){
		vec3 painted=texture(paint_color,uv).rgb;
		authored=texture(paint_data,uv).rgb;
		// Keep botanical vertex color and edge shading as part of the authored leaf.
		c=mix(c,painted,0.64);
		h=mix(h,authored.r,0.48);
	}
	NORMAL=perturb(normalize(NORMAL),VERTEX,h,relief_strength);
	ALBEDO=clamp(c,vec3(0.0),vec3(1.0));
	ROUGHNESS=clamp(base_roughness+(detail-0.5)*0.2-(leaf_surface?wax:0.0),0.25,0.98);
	if(has_painted && leaf_surface){ROUGHNESS=mix(ROUGHNESS,clamp(authored.g-wax,0.25,0.98),0.58);}
	METALLIC=0.0;
	SPECULAR=leaf_surface?0.36+wax*0.25:0.32;
}
