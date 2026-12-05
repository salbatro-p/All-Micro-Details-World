shader_type spatial;
render_mode diffuse_burley, cull_disabled, depth_prepass_alpha;
uniform vec3 disturbance = vec3(0.0,0.0,0.0);
uniform vec2 wake_velocity = vec2(0.0);
uniform float motion_scale = 1.0;
uniform float rain_amount = 0.0;
uniform bool review_style = false;
uniform bool has_visual_depth = false;
uniform sampler2D visual_depth : filter_linear, repeat_disable;
uniform vec2 depth_origin = vec2(0.0);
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
	float t=TIME*motion_scale;
	float depth=3.0;
	float confidence=0.0;
	vec2 depth_pos=p-depth_origin;
	if (has_visual_depth && all(greaterThanEqual(depth_pos,vec2(0.0))) && all(lessThanEqual(depth_pos,vec2(160.0)))) {
		vec2 reading=texture(visual_depth,(depth_pos+vec2(1.0))/162.0).rg;
		depth=reading.r*4.0-1.0;
		confidence=smoothstep(.90,.999,reading.g);
	}
	float a=sin(dot(p,vec2(0.64,1.03))+t*0.31);
	float b=sin(dot(p,vec2(-1.27,0.39))-t*0.42);
	float c=sin(2.82*p.x+0.33*p.y+t*0.37+a);
	float ripple=(a*0.47+b*0.35+c*0.18)*0.5+0.5;
	vec2 offset=p-disturbance.xy;
	float wake_d=length(offset);
	vec2 heading=wake_velocity/max(length(wake_velocity),.001);
	float back=-dot(offset,heading);
	float side=abs(heading.x*offset.y-heading.y*offset.x);
	float trail=smoothstep(.06,.45,length(wake_velocity))*smoothstep(-.25,.35,back)*(1.0-smoothstep(2.8,4.8,back))*(1.0-smoothstep(4.0,5.2,wake_d));
	float wedge=1.0-smoothstep(.12,.55,abs(side-max(back,0.0)*.34));
	float wake=disturbance.z*motion_scale*max(
		(1.0-smoothstep(.3,1.65,wake_d))*pow(.5+.5*sin(wake_d*8.0-t*5.2),3.0),
		trail*wedge*pow(.5+.5*sin(back*8.0-t*4.7),2.0));
	vec2 gradient=cos(dot(p,vec2(.64,1.03))+t*.31)*vec2(.64,1.03)*.047;
	gradient+=cos(dot(p,vec2(-1.27,.39))-t*.42)*vec2(-1.27,.39)*.034;
	gradient+=cos(2.82*p.x+.33*p.y+t*.37+a)*vec2(2.82,.33)*.012;
	// Local rain rings use periodic cells, no screen/depth-buffer reads or extra pass.
	vec2 cell=floor(p*1.5);
	float phase=fract(sin(dot(cell,vec2(127.1,311.7)))*43758.5453);
	vec2 local=fract(p*1.5)-vec2(.5);
	float radius=length(local);
	float age=fract(t*1.1+phase);
	float ring=sin((radius-age*.7)*37.0)*exp(-abs(radius-age*.7)*24.0)*(1.0-age);
	gradient+=local/max(radius,.02)*ring*rain_amount*.05*motion_scale;
	vec3 wave_normal=normalize(vec3(-gradient.x,1.0,-gradient.y));
	NORMAL=normalize(mat3(VIEW_MATRIX)*wave_normal);
	float glancing=pow(1.0-abs(dot(normalize(NORMAL),normalize(VIEW))),3.0);
	vec3 deep=mix(vec3(.012,.075,.22),vec3(.035,.24,.46),ripple*.65+glancing*.28);
	vec3 shallow=mix(vec3(.025,.38,.39),vec3(.12,.73,.67),ripple*.65+glancing*.28);
	float shallows=(1.0-smoothstep(.45,2.4,depth))*confidence;
	vec3 color=mix(deep,shallow,shallows);
	// Intermittent painted surf confined to the approximate terrain depth, never a collision effect.
	float surf=confidence*smoothstep(.02,.16,depth)*(1.0-smoothstep(.48,1.10,depth));
	float crest=smoothstep(.66,.92,ripple+.13*sin(depth*11.0-t*1.7));
	float foam=clamp(surf*crest*.75+wake*.72,0.0,.88);
	if (review_style) {
		// Painted wave bands on the existing visual depth grid; no displacement.
		float wash=.5+.5*sin(p.x*.18+p.y*.31+a*.70);
		color=mix(color,mix(vec3(.025,.18,.36),vec3(.08,.59,.53),shallows),.27+.12*wash);
		float break_line=smoothstep(.52,.79,.5+.5*sin(depth*15.5-t*1.1+b*.66));
		float shore_edge=confidence*smoothstep(.035,.12,depth)*(1.0-smoothstep(.42,.80,depth));
		foam=clamp(max(foam,shore_edge*break_line*(.44+.34*ripple)),0.0,.88);
	}
	ALBEDO=mix(color,vec3(.88,.95,.93),foam);
	float silk=pow(max(0.0,sin(dot(p,vec2(2.66,-1.48))+t*0.88+a*1.08)),9.0);
	float chop=pow(0.5+0.5*sin(dot(p,vec2(5.1,3.07))+t*1.2+b*2.1),7.0);
	ALBEDO+=vec3(0.09,0.15,0.17)*silk*(0.15+0.60*glancing)*(0.40+0.60*a*a);
	ALPHA=clamp(mix(mix(.43,.82,1.0-shallows),.90,glancing)+chop*.035+foam*.12,0.0,.96);
	EMISSION=vec3(0.01,0.03,0.033)+vec3(0.031,0.068,0.056)*smoothstep(0.83,1.0,ripple);
	ROUGHNESS=mix(.23+.20*ripple,.79,foam);
	METALLIC=0.0;
	SPECULAR=.5;
}
