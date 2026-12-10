shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D grain_map : repeat_enable, filter_linear_mipmap;
uniform sampler2D structure_map : repeat_enable, filter_linear_mipmap;
uniform sampler2D paint_color : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D paint_data : repeat_enable, filter_linear_mipmap;
uniform bool has_painted = false;
uniform float paint_weight = 0.72;
uniform vec4 base_tint : source_color = vec4(1.0);
uniform bool vertex_palette = true;
uniform float material_roughness = 0.72;
uniform float mineral_metal = 0.0;
uniform float layer_strength = 0.0;
uniform float relief_strength = 0.018;
uniform float mineral_scale = 1.0;
uniform float vein_strength = 0.0;
uniform vec4 vein_tint : source_color = vec4(0.5,0.5,0.5,1.0);
uniform float pore_strength = 0.15;
uniform float crystal_strength = 0.0;
varying vec3 object_position;
varying vec3 object_normal;
varying vec4 specimen_color;

float triplanar(sampler2D tex, vec3 p, vec3 w) {
	return texture(tex,p.yz).r*w.x+texture(tex,p.xz).r*w.y+texture(tex,p.xy).r*w.z;
}
vec3 triplanar_rgb(sampler2D tex, vec3 p, vec3 w) {
	return texture(tex,p.yz).rgb*w.x+texture(tex,p.xz).rgb*w.y+texture(tex,p.xy).rgb*w.z;
}
// Surface-gradient bump in view space; no tangent/UV assumptions on the stone mesh.
vec3 perturb(vec3 n, vec3 pos, float height, float strength) {
	vec3 sx=dFdx(pos), sy=dFdy(pos);
	vec3 r1=cross(sy,n), r2=cross(n,sx);
	float det=dot(sx,r1);
	float safe_det=max(abs(det),0.00000001);
	vec3 gradient=(r1*dFdx(height)+r2*dFdy(height))*sign(det)/safe_det;
	float l=length(gradient);
	return normalize(n-gradient*(strength/max(1.0,l*strength*2.0)));
}
void vertex(){
	object_position=VERTEX;
	object_normal=NORMAL;
	specimen_color=COLOR;
}
void fragment(){
	vec3 w=pow(abs(normalize(object_normal)),vec3(5.0));
	w/=max(w.x+w.y+w.z,0.0001);
	vec3 p=object_position*mineral_scale;
	float structure=triplanar(structure_map,p*0.82,w);
	float grain=triplanar(grain_map,p*2.1,w);
	float fine=triplanar(grain_map,p*6.5+vec3(0.31,0.57,0.13),w);
	float vein=1.0-smoothstep(0.035,0.125,abs(sin(p.y*17.0+p.x*5.0+structure*6.0)));
	float layers=mix(1.0,mix(0.68,1.21,smoothstep(0.16,0.82,sin(p.y*28.0+structure*3.2)*0.5+0.5)),layer_strength);
	float pores=smoothstep(0.57,0.80,fine)*pore_strength;
	vec3 c=(vertex_palette?specimen_color.rgb:vec3(1.0))*base_tint.rgb;
	c*= (0.77+0.32*structure+0.13*grain)*layers*(1.0-pores);
	c=mix(c,vein_tint.rgb,vein*vein_strength*(0.45+0.55*structure));
	vec3 authored=vec3(0.5,material_roughness,0.0);
	if(has_painted){
		vec3 painted=triplanar_rgb(paint_color,p*0.64,w);
		authored=triplanar_rgb(paint_data,p*0.64,w);
		c=mix(c,painted,paint_weight);
	}
	float facet=smoothstep(0.53,0.72,grain)*crystal_strength;
	float height=(grain-0.5)*0.55+(structure-0.5)*0.36+(fine-0.5)*0.09+vein*vein_strength*0.14-pores;
	if(has_painted){height=mix(height,authored.r-0.5,0.48*paint_weight);}
	NORMAL=perturb(normalize(NORMAL),VERTEX,height,relief_strength);
	ALBEDO=clamp(c,vec3(0.0),vec3(1.0));
	METALLIC=clamp(mineral_metal*(0.45+0.55*smoothstep(0.42,0.68,structure))*(1.0-pores),0.0,1.0);
	ROUGHNESS=clamp(material_roughness+(grain-0.5)*0.27+pores*0.18-facet*0.24,0.12,0.98);
	if(has_painted){
		ROUGHNESS=mix(ROUGHNESS,clamp(authored.g,0.12,0.98),paint_weight*0.65);
		// Blue is a metal mask, scaled by the existing material's physical profile.
		METALLIC=mix(METALLIC,authored.b*mineral_metal,paint_weight*0.60);
	}
	SPECULAR=0.42+facet*0.15;
}
