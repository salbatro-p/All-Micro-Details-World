shader_type spatial;
render_mode diffuse_burley, cull_disabled, specular_disabled;
uniform float wind = 0.035;
uniform float motion_scale = 1.0;
uniform float weather_wind = 1.0;
uniform float detail_distance = 0.0;
uniform bool camera_clearance = false;
uniform bool production_corridor=false;
uniform vec3 production_player=vec3(0.0);
uniform bool needle_pattern = false;
uniform sampler2D needle_mask : filter_linear_mipmap, repeat_disable;
varying vec3 world;
varying float blade;
void vertex() {
	world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	blade=max(VERTEX.y,0.0);
	float sway=sin(world.x*0.27+world.z*0.17+TIME*1.3)+sin(world.z*0.47-TIME*1.75)*0.38;
	// Bend from the root; cap canopy movement so branches remain attached.
	float bend=min(blade,1.8);
	float gust=.78+.22*sin(world.x*.08+world.z*.11+TIME*.43);
	VERTEX.x+=sway*bend*wind*motion_scale*weather_wind*gust;
	VERTEX.z+=cos(world.x*0.19+TIME*1.2)*bend*wind*.62*motion_scale*weather_wind*gust;
}
float mark(vec3 p) {
	return fract(sin(dot(p,vec3(36.72,58.41,35.1)))*1324.234);
}
void fragment() {
	if(needle_pattern && UV.x>=0.0) {
		vec2 mask=texture(needle_mask,UV).rg;
		float distant=smoothstep(12.0,32.0,distance(world,CAMERA_POSITION_WORLD));
		// Stable distant coverage instead of disappearing subpixel needles.
		float coverage=mix(mask.r,mask.g*.76,distant);
		if(coverage<.42) { discard; }
	}
	// Opaque screen-door fade keeps depth writes and works in Compatibility.
	if(detail_distance>0.0) {
		float coverage=1.0-smoothstep(detail_distance-7.0,detail_distance,distance(world,CAMERA_POSITION_WORLD));
		float threshold=fract(52.9829189*fract(dot(floor(FRAGCOORD.xy),vec2(.06711056,.00583715))));
		if(coverage<threshold) { discard; }
	}
	if(camera_clearance) {
		float distance_to_camera = distance(world,CAMERA_POSITION_WORLD);
		float coverage = smoothstep(.59,1.10,distance_to_camera);
		if(production_corridor){
			vec3 ray=production_player-CAMERA_POSITION_WORLD;
			float t=clamp(dot(world-CAMERA_POSITION_WORLD,ray)/max(dot(ray,ray),.0001),0.,1.);
			float clearance=length(world-(CAMERA_POSITION_WORLD+t*ray));
			coverage=min(coverage,smoothstep(.68,1.25,clearance));
		}
		float dither = fract(52.9829189*fract(dot(floor(FRAGCOORD.xy),vec2(0.06711056,0.00583715))));
		if(coverage<dither) { discard; }
	}
	// Fade subpixel stipple, keep broad brush tone on distant foliage.
	float footprint=max(length(dFdx(world)),length(dFdy(world)));
	float detail=1.0-smoothstep(.025,.12,footprint);
	vec3 p=floor(world*vec3(35.0,58.0,35.0));
	float strokes=mix(.935,.89+mark(p)*.09,detail);
	float wash=.94+.10*sin(world.x*4.2+world.y*5.7+world.z*1.9)*sin(world.z*2.7-world.y*1.5);
	strokes*=mix(.94,wash,detail);
	float lit=clamp(blade*.67,0.0,1.0);
	// Cooler shaded roots, warm upper leaves; keep the authored per-leaf colors.
	ALBEDO=COLOR.rgb*strokes*mix(vec3(.75,.91,.91),vec3(1.13,1.08,.86),lit);
	EMISSION=COLOR.rgb*(.012+.026*lit);
	BACKLIGHT=COLOR.rgb*.13;
	ROUGHNESS=0.91;
}
