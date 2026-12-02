shader_type spatial;
render_mode diffuse_burley, cull_disabled, depth_prepass_alpha;
uniform vec3 disturbance = vec3(0.0,0.0,0.0);
uniform bool use_coastal_mask = false;
uniform sampler2D coastal_mask : filter_nearest, repeat_disable;
uniform vec2 mask_origin = vec2(0.0);
varying vec3 pos;
void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
void fragment(){
	vec2 p=pos.xz;
	if (use_coastal_mask) {
		vec2 uv=(p-mask_origin)/160.0;
		if (all(greaterThanEqual(uv,vec2(0.0))) && all(lessThan(uv,vec2(1.0))) && texture(coastal_mask,uv).r<0.5) {
			discard;
		}
	}
	float a=sin(dot(p,vec2(0.64,1.03))+TIME*0.31);
	float b=sin(dot(p,vec2(-1.27,0.39))-TIME*0.42);
	float c=sin(2.82*p.x+0.33*p.y+TIME*0.37+a);
	float ripple=(a*0.47+b*0.35+c*0.18)*0.5+0.5;
	float wake_d=distance(p,disturbance.xy);
	float wake=disturbance.z*clamp(1.0-wake_d/5.0,0.0,1.0)*pow(0.5+0.5*sin(wake_d*7.0-TIME*5.2),3.0);
	float glancing=pow(1.0-abs(dot(normalize(NORMAL),normalize(VIEW))),3.0);
	ALBEDO=mix(vec3(0.024,0.122,0.146),vec3(0.20,0.38,0.39),ripple*0.66+glancing*0.31)+vec3(0.18,0.30,0.27)*wake;
	float silk=pow(max(0.0,sin(dot(p,vec2(2.66,-1.48))+TIME*0.88+a*1.08)),9.0);
	float chop=pow(0.5+0.5*sin(dot(p,vec2(5.1,3.07))+TIME*1.2+b*2.1),7.0);
	ALBEDO+=vec3(0.09,0.15,0.17)*silk*(0.15+0.60*glancing)*(0.40+0.60*a*a);
	ALPHA=mix(0.53,0.88,glancing)+chop*0.055;
	EMISSION=vec3(0.01,0.03,0.033)+vec3(0.031,0.068,0.056)*smoothstep(0.83,1.0,ripple);
	ROUGHNESS=0.26+0.20*ripple;
	METALLIC=0.35;
}
