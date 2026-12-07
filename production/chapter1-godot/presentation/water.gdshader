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
	// World-space footprint attenuates small painted highlights at distance.
	float footprint=max(length(dFdx(p)),length(dFdy(p)));
	float fine=1.0-smoothstep(.055,.32,footprint);
	float depth=3.0;
	float confidence=0.0;
	vec2 depth_pos=p-depth_origin;
	if (has_visual_depth && all(greaterThanEqual(depth_pos,vec2(0.0))) && all(lessThanEqual(depth_pos,vec2(160.0)))) {
		vec2 reading=texture(visual_depth,(depth_pos+vec2(1.0))/162.0).rg;
		depth=reading.r*4.0-1.0;
		confidence=smoothstep(.90,.999,reading.g);
	}
	// Slow cross-swell modulation breaks the repeated parallel wave stripes.
	float swell=sin(dot(p,vec2(.11,-.17))+t*.09);
	float wave_a=dot(p,vec2(.64,1.03))+t*.31+swell*.72;
	float wave_b=dot(p,vec2(-1.27,.39))-t*.42+swell*.48;
	float a=sin(wave_a);
	float b=sin(wave_b);
	float c=sin(2.82*p.x+.33*p.y+t*.37+a+swell*.31);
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
	vec2 gradient=cos(wave_a)*vec2(.64,1.03)*.047;
	gradient+=cos(wave_b)*vec2(-1.27,.39)*.034;
	gradient+=cos(2.82*p.x+.33*p.y+t*.37+a+swell*.31)*vec2(2.82,.33)*.012;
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
	// Three painterly depth bands: mineral shallows, jade shelf and blue open water.
	// Use the existing exact depth map; low confidence never invents a shoal.
	float shallows=(1.0-smoothstep(.45,2.4,depth))*confidence;
	float sand_water=(1.0-smoothstep(.10,.72,depth))*confidence;
	vec3 deep=mix(vec3(.018,.095,.19),vec3(.075,.24,.34),ripple*.60+glancing*.25);
	vec3 shelf=mix(vec3(.035,.26,.25),vec3(.18,.48,.43),ripple*.60);
	vec3 shoal=mix(vec3(.23,.39,.32),vec3(.42,.60,.48),ripple*.48);
	vec3 color=mix(mix(deep,shelf,shallows),shoal,sand_water*.82);
	// Preserve the shallows/deep distinction under rain.
	color=mix(color,mix(vec3(.11,.20,.26),vec3(.22,.33,.29),shallows),rain_amount*.18);
	// Directional sky-colour wash rather than a uniformly luminous cyan stripe.
	color=mix(color,vec3(.36,.49,.53),glancing*.36);
	// Intermittent painted surf confined to the approximate terrain depth, never a collision effect.
	float surf=confidence*smoothstep(.015,.12,depth)*(1.0-smoothstep(.32,.88,depth));
	// Interrupted foam ribbons follow the depth contour without touching the simulation.
	float broken=.5+.5*sin(dot(p,vec2(.38,-.24))+b*.85);
	float crest=smoothstep(.72,.96,ripple+.10*sin(depth*9.0-t*1.5));
	float foam=clamp(surf*crest*(.32+.40*broken)+wake*.72,0.0,.82);
	if (review_style) {
		// Painted wave bands on the existing visual depth grid; no displacement.
		float wash=.5+.5*sin(p.x*.18+p.y*.31+a*.70);
		color=mix(color,mix(vec3(.04,.16,.28),vec3(.17,.43,.37),shallows),.12+.08*wash);
		float break_line=smoothstep(.68,.90,.5+.5*sin(depth*11.5-t*.85+b*.66));
		float shore_edge=confidence*smoothstep(.025,.10,depth)*(1.0-smoothstep(.26,.54,depth));
		foam=clamp(max(foam,shore_edge*break_line*(.22+.50*broken)),0.0,.82);
	}
	ALBEDO=mix(color,vec3(.80,.87,.82),foam);
	float silk=pow(max(0.0,sin(dot(p,vec2(2.66,-1.48))+t*0.88+a*1.08)),9.0);
	float chop=pow(0.5+0.5*sin(dot(p,vec2(5.1,3.07))+t*1.2+b*2.1),7.0);
	ALBEDO+=vec3(.07,.11,.12)*silk*fine*(.15+.60*glancing)*(.40+.60*a*a);
	ALPHA=clamp(mix(mix(.40,.82,1.0-shallows),.90,glancing)+chop*.025*fine+foam*.12,0.0,.96);
	EMISSION=vec3(.006,.014,.018)+vec3(.012,.024,.022)*smoothstep(.83,1.0,ripple);
	ROUGHNESS=mix(.23+.20*ripple,.79,foam);
	METALLIC=0.0;
	SPECULAR=.5;
}
