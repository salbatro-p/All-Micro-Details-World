shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec4 tint : source_color = vec4(0.55,0.53,0.49,1.0);
uniform float brush_scale = 6.0;
uniform float worn = 0.25;
uniform float metal = 0.0;
uniform float rough = 0.84;
uniform bool vertex_palette = false;
uniform bool geological = false;
uniform bool object_space_brush = false;
uniform bool ruin_masonry = false;
uniform bool camera_clearance = false;
uniform bool first_shore = false;
uniform float environment_wetness = 0.0;
uniform bool headland_trail = false;
uniform bool lookout_trails = false;
// Private look-development maps; normal game uses the original shader branch.
uniform bool production_art_grade = false;
uniform bool review_materials = false;
uniform bool review_bark = false;
uniform bool review_finish = false;
uniform bool review_stone_surface = false;
uniform bool review_asset_palette = false;
uniform sampler2D review_moss_albedo : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D review_soil_albedo : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D review_stone_albedo : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D review_moss_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D review_soil_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D review_stone_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D review_moss_roughness : filter_linear_mipmap, repeat_enable;
uniform sampler2D review_soil_roughness : filter_linear_mipmap, repeat_enable;
uniform sampler2D review_stone_roughness : filter_linear_mipmap, repeat_enable;
varying vec3 position_ws;
varying vec3 position_local;
varying vec3 normal_ws;
varying vec4 strata_color;
void vertex(){
	position_local=VERTEX;
	position_ws=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	normal_ws=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	strata_color=COLOR;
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
float trace(vec2 p,vec2 a,vec2 b){
	vec2 t=b-a;
	return length(p-a-t*clamp(dot(p-a,t)/dot(t,t),0.0,1.0));
}
void fragment(){
	if (camera_clearance) {
		float coverage=smoothstep(0.95,1.80,distance(position_ws,CAMERA_POSITION_WORLD));
		float threshold=fract(52.9829189*fract(dot(floor(FRAGCOORD.xy),vec2(0.06711056,0.00583715))));
		if (coverage<threshold) { discard; }
	}
	vec3 p=(object_space_brush ? position_local : position_ws) * brush_scale;
	float broad=n(p*0.28);
	float marks=n(p*vec3(1.30,0.48,1.65)+vec3(11.1,2.8,0.0));
	float grain=n(p*2.3);
	float tone=mix(broad,marks,0.42)*0.79+grain*0.21;
	float stroke=smoothstep(0.25,0.72,tone);
	vec3 base=review_asset_palette ? COLOR.rgb : tint.rgb;
	// Match the gameplay vegetation zones without introducing hard color rings.
	float mountain_zone=0.0;
	float bare_rock=0.0;
	float summit_tone=0.0;
	if(vertex_palette && first_shore){
		float radius=length(position_ws.xz);
		mountain_zone=smoothstep(64.0,82.0,radius);
		float remote=smoothstep(290.0,330.0,radius);
		float treeline=mix(78.0,170.0,remote);
		float coverline=mix(105.0,240.0,remote);
		float up=normalize(normal_ws).y;
		float face=1.0-smoothstep(.72,.86,up);
		float altitude=smoothstep(treeline-12.0,coverline,position_ws.y);
		bare_rock=max(face,altitude)*mountain_zone;
		summit_tone=smoothstep(coverline-12.0,coverline+55.0,position_ws.y)*mountain_zone;
	}

	float review_path=0.0;
	// Derive terrain colors continuously in world space so a remeshed chunk does not introduce a square palette edge.
	if (vertex_palette) {
		float high=clamp((position_ws.y-1.0)/7.0,0.0,1.0);
		vec3 vegetation=mix(vec3(.14,.30,.105),vec3(.36,.49,.16),high);
		float meadow=smoothstep(.30,.73,broad);
		vegetation=mix(vegetation,vec3(.47,.57,.18),meadow*.32);
		vec3 sand=vec3(.74,.64,.44);
		float coast=smoothstep(0.12,1.09,position_ws.y+(broad-0.5)*0.24);
		base=mix(sand,vegetation,coast);
		float crag=smoothstep(0.63,0.96,1.0-normal_ws.y);
		vec3 strata=mix(vec3(.36,.41,.44),vec3(.73,.70,.61),smoothstep(.25,.72,marks));
		float split=n(position_ws*vec3(1.8,1.45,1.8)+vec3(11.3,8.2,4.0));
		float slabs=smoothstep(0.55,0.74,split)*smoothstep(0.1,0.64,1.0-normal_ws.y);
		base=mix(base,strata,max(crag*.90,slabs*.85));
		float pebble=smoothstep(0.66,0.82,n(position_ws*vec3(11.0,8.0,11.0)));
		float grit=0.55+0.45*n(position_ws*46.0);
		base=mix(base,vec3(0.28,0.31,0.28)*grit,pebble*(1.0-coast)*0.60);
		float moss=smoothstep(0.44,0.74,n(position_ws*vec3(3.9,2.8,3.9)));
		base=mix(base,vec3(0.27,0.34,0.16),moss*coast*0.28);
		// Coastal material hierarchy: wet mineral shore, warm dry soil, moss and teal slate.
		// Reuse existing noise samples; no additional texture or noise evaluation.
		if (first_shore) {
			float wet=1.0-smoothstep(0.24,0.72,position_ws.y+(broad-.5)*.12);
			base=mix(base,vec3(.37,.43,.37)*(0.83+grain*.24),wet*.35);
			float sediment=smoothstep(.40,.65,marks)*smoothstep(.25,.76,1.0-normal_ws.y);
			base=mix(base,vec3(.54,.56,.49),sediment*.25);
			float canopy_floor=smoothstep(.52,.76,broad)*coast*smoothstep(.45,.82,normal_ws.y);
			base=mix(base,vec3(.15,.27,.20),canopy_floor*.28);
		}
		// Uneven, cool shale at the rock ridge; a lighter apron makes the split silhouette readable.
		if (first_shore) {
			float approach=1.0-smoothstep(1.7,7.5,length((position_ws.xz-vec2(-10.1,-17.8))*vec2(1.08,.82))+(broad-.5)*2.0);
			float bands=smoothstep(.25,.72,marks);
			base=mix(base,mix(vec3(.155,.196,.203),vec3(.365,.36,.298),bands),approach*.66);
		}
	}
	if(first_shore && position_ws.x > -4.0 && position_ws.x < 21.0 && position_ws.z > -3.0 && position_ws.z < 13.0 && normal_ws.y > .45){
		vec2 r=position_ws.xz;
		float route=min(min(trace(r,vec2(-1,0),vec2(2,2)),trace(r,vec2(2,2),vec2(6,2.6))),
			min(min(trace(r,vec2(6,2.6),vec2(9,5.7)),trace(r,vec2(9,5.7),vec2(13,7.4))),trace(r,vec2(13,7.4),vec2(18,10))));
		float blend=1.0-smoothstep(.55,1.4,route+(marks-.5)*.48);
		base=mix(base,vec3(.48,.35,.20)*(0.88+grain*.27),blend*.82);
		review_path=max(review_path,blend);
	}
	if(headland_trail && normal_ws.y>.60 && position_ws.x>8. && position_ws.x<29. && abs(position_ws.z-4.)<3.){
		vec2 t=position_ws.xz;
		float d=min(trace(t,vec2(9.,5.7),vec2(14.,3.4)),min(trace(t,vec2(14.,3.4),vec2(19.,2.8)),trace(t,vec2(19.,2.8),vec2(27.,4.))));
		float edge=1.-smoothstep(.39,1.14,d+(marks-.5)*.52);
		base=mix(base,mix(vec3(.22,.27,.25),vec3(.38,.34,.25),grain),edge*.83);
		review_path=max(review_path,edge);
	}
	if(lookout_trails && normal_ws.y > .55 && position_ws.x > 28. && position_ws.x < 71. && position_ws.z > 4.6 && position_ws.z < 15.5){
		vec2 t=position_ws.xz;
		float approach=min(trace(t,vec2(29.,5.5),vec2(31.,6.95)),
			min(trace(t,vec2(31.,6.95),vec2(40.5,6.95)),trace(t,vec2(40.5,6.95),vec2(40.2,12.1))));
		float low=min(trace(t,vec2(40.2,12.1),vec2(43.6,9.1)),
			min(trace(t,vec2(43.6,9.1),vec2(49.,7.5)),min(trace(t,vec2(49.,7.5),vec2(56.,7.65)),
			min(trace(t,vec2(56.,7.65),vec2(62.,9.)),trace(t,vec2(62.,9.),vec2(67.,12.5))))));
		float ridge=trace(t,vec2(41.,12.5),vec2(69.5,12.5));
		float edge=1.-smoothstep(.52,1.32,min(approach,low)+(marks-.5)*.49);
		float chalk=1.-smoothstep(.36,1.02,ridge+(marks-.5)*.52);
		base=mix(base,mix(vec3(.39,.29,.16),vec3(.56,.44,.28),grain),edge*.90);
		base=mix(base,mix(vec3(.32,.34,.29),vec3(.53,.49,.36),grain),chalk*.88);
		review_path=max(review_path,max(edge,chalk));
	}
	// Coherent inclined bedding across the coastal outcrop, not painted brick joints.
	if (geological) {
		base=mix(base,mix(vec3(.38,.42,.45),vec3(.74,.70,.59),smoothstep(.18,.82,broad)),.48);
		float bedding=position_ws.y*2.9+position_ws.x*.72-position_ws.z*.39+(broad-.5)*.24;
		float band=fract(bedding);
		float seam=1.0-smoothstep(.035,.12,min(band,1.0-band));
		float shelf=smoothstep(.18,.30,band)*(1.0-smoothstep(.63,.85,band));
		base=mix(base,base*vec3(.61,.75,.82),seam*.62);
		base=mix(base,base*vec3(1.28,1.17,.96),shelf*.25);
		float lichen=smoothstep(.61,.79,marks)*smoothstep(.38,.90,normal_ws.y);
		base=mix(base,vec3(.27,.32,.21),lichen*.46);
	}
	// Weathered worked stone: irregular stains, not natural bedding or false structural cracks.
	if (ruin_masonry) {
		base=mix(base,vec3(.70,.66,.55),.35);
		float patina=smoothstep(.38,.72,broad)*(.35+.65*smoothstep(.12,.85,normal_ws.y));
		float runoff=smoothstep(.55,.78,marks)*(1.0-smoothstep(.30,.82,abs(normal_ws.y)));
		base=mix(base,base*vec3(.77,.88,.83),runoff*.48);
		base=mix(base,vec3(.25,.32,.26),patina*.34);
		base=mix(base,base*vec3(1.12,1.08,.94),smoothstep(.55,.77,grain)*.18);
	}
	float mapped_rough=rough-0.18*stroke;
	// The existing route, wet shore and slope masks remain authoritative.
	if (review_materials && vertex_palette) {
		float soil=max(review_path,1.0-smoothstep(.20,1.12,position_ws.y));
		float rock=max(smoothstep(.16,.65,1.0-normal_ws.y)*(1.0-review_path),bare_rock);
		vec2 uv=position_ws.xz/2.4;
		vec3 m=texture(review_moss_albedo,uv).rgb;
		vec3 d=texture(review_soil_albedo,uv*.91).rgb;
		vec3 r=texture(review_stone_albedo,uv*.78).rgb;
		// Horizontal projection stretches on steep cliffs. Blend three world
		// projections for rock only, with the same scale across chunk borders.
		vec2 rock_x=position_ws.zy*(.78/2.4);
		vec2 rock_y=uv*.78;
		vec2 rock_z=position_ws.xy*(.78/2.4);
		vec3 weights=pow(abs(normalize(normal_ws)),vec3(5.0));
		weights/=max(dot(weights,vec3(1.0)),.0001);
		float projected=smoothstep(.12,.6,bare_rock);
		if(projected>.001){
			vec3 cliffs=texture(review_stone_albedo,rock_x).rgb*weights.x+r*weights.y+texture(review_stone_albedo,rock_z).rgb*weights.z;
			r=mix(r,cliffs,projected);
		}
		vec3 painted=mix(mix(m,d,soil),r,rock);
		base=mix(base,painted,.60);
		// Owner's sunlit limestone and meadow reference: retain mapped detail and route masks.
		if (review_finish) {
			vec3 meadow_color=mix(vec3(.19,.34,.075),vec3(.38,.53,.12),smoothstep(.22,.76,broad));
			vec3 chalk_color=mix(vec3(.38,.41,.43),vec3(.76,.72,.61),smoothstep(.21,.79,marks));
			vec3 sand_color=mix(vec3(.48,.36,.21),vec3(.82,.72,.49),smoothstep(.19,.77,broad));
			vec3 dry=mix(mix(meadow_color,sand_color,soil),chalk_color,rock);
			base=mix(base,dry,.48*(1.0-review_path));
		}
		vec3 map_n=mix(mix(texture(review_moss_normal,uv).xyz,texture(review_soil_normal,uv*.91).xyz,soil),texture(review_stone_normal,uv*.78).xyz,rock)*2.0-1.0;
		// World-projected micro normal; no dependency on generated terrain tangents.
		vec3 axis=abs(normal_ws.x)<.95 ? vec3(1.0,0.0,0.0) : vec3(0.0,0.0,1.0);
		vec3 tangent=normalize(axis-normal_ws*dot(axis,normal_ws));
		vec3 bitangent=normalize(cross(normal_ws,tangent));
		NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*(tangent*map_n.x+bitangent*map_n.y)*mix(.30,.08,projected));
		float stone_rough=texture(review_stone_roughness,rock_y).r;
		if(projected>.001){
			float cliff_rough=texture(review_stone_roughness,rock_x).r*weights.x+stone_rough*weights.y+texture(review_stone_roughness,rock_z).r*weights.z;
			stone_rough=mix(stone_rough,cliff_rough,projected);
		}
		mapped_rough=mix(mix(texture(review_moss_roughness,uv).r,texture(review_soil_roughness,uv*.91).r,soil),stone_rough,rock);
	}
	if (review_materials && (geological || ruin_masonry || review_stone_surface)) {
		vec2 uv=position_ws.xz/.95;
		if(abs(normal_ws.y)<.55) { uv=abs(normal_ws.x)>abs(normal_ws.z) ? position_ws.zy/.95 : position_ws.xy/.95; }
		base=mix(base,texture(review_stone_albedo,uv).rgb,.46);
		mapped_rough=texture(review_stone_roughness,uv).r;
		if (review_finish) {
			vec3 nmap=texture(review_stone_normal,uv).xyz*2.0-1.0;
			vec3 axis=abs(normal_ws.x)<.85 ? vec3(1.,0.,0.) : vec3(0.,0.,1.);
			vec3 tangent=normalize(axis-normal_ws*dot(axis,normal_ws));
			vec3 bitangent=normalize(cross(normal_ws,tangent));
			NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*(tangent*nmap.x+bitangent*nmap.y)*.40);
			// Warm exposed planes and cool weathered seams, without flattening the texture.
			vec3 limestone=mix(vec3(.39,.43,.46),vec3(.75,.71,.61),smoothstep(.18,.82,marks));
			base=mix(base,limestone,.42);
			float moss=smoothstep(.48,.74,broad)*smoothstep(.20,.85,normal_ws.y);
			base=mix(base,texture(review_moss_albedo,position_ws.xz/1.8).rgb,moss*.48);
		}
	}
	if (review_bark) {
		float angle=atan(position_local.z,position_local.x);
		float curve=.7*sin(position_local.y*5.0)+.4*sin(position_local.y*12.0+angle*3.0);
		float ridge=.5+.5*sin(angle*19.0+curve);
		float groove=smoothstep(.70,.98,ridge);
		float root=(1.-smoothstep(-.87,-.35,position_local.y))*smoothstep(.38,.73,marks);
		base=mix(base*.72,base*1.18,1.-groove);
		base=mix(base,vec3(.16,.24,.13),root*.60);
		mapped_rough=.89;
	}
	// Enforce rock-dominant cliffs even after texture and coastal color grading.
	if(vertex_palette && mountain_zone>0.0){
		vec3 cliff=mix(vec3(.25,.31,.34),vec3(.55,.53,.47),smoothstep(.20,.80,marks*.68+broad*.32));
		base=mix(base,cliff*(.86+.22*grain),bare_rock*.82);
		base=mix(base,vec3(.70,.72,.68)*(.84+.16*grain),summit_tone*.57);
	}
	// Exposed mineral faces are tagged by the volume mesher, including P02.
	if(vertex_palette && strata_color.a<.95){
		base=mix(base,strata_color.rgb*(.86+.14*grain),clamp((1.0-strata_color.a)*.94,0.0,.85));
	}
	float wet_surface=0.0;
	if(vertex_palette || geological || ruin_masonry) {
		float tidal=(1.0-smoothstep(.20,.68,position_ws.y))*float(vertex_palette);
		wet_surface=max(tidal*.70,environment_wetness*smoothstep(.05,.70,normal_ws.y));
		base*=1.0-wet_surface*.23;
		// Foot-scale relief fades before it can shimmer in the distance.
		float relief=(1.0-smoothstep(8.0,27.0,distance(position_ws,CAMERA_POSITION_WORLD)))*.055;
		vec3 grain_gradient=vec3(cos(position_ws.x*19.0+position_ws.z*7.0),0.0,sin(position_ws.z*21.0-position_ws.x*5.0));
		grain_gradient-=normal_ws*dot(grain_gradient,normal_ws);
		NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*grain_gradient*relief);
	}
	// Production art grading only, preserves private review and base appearance.
	if(production_art_grade && vertex_palette){
		float lum=dot(base,vec3(.2126,.7152,.0722));
		float shore=1.0-smoothstep(.35,1.25,position_ws.y);
		vec3 neutral=mix(vec3(.38,.46,.35),vec3(.62,.53,.41),max(shore,review_path));
		base=mix(base,vec3(lum)*neutral*2.0,.28);
		base*=mix(vec3(.82,.88,.91),vec3(.94,.91,.82),max(shore,review_path));
	}
	vec3 cool=vec3(0.79,0.90,1.02);
	vec3 warm=vec3(1.14,1.065,0.92);
	ALBEDO=base*mix(cool,warm,stroke)*(1.0+worn*(2.0*tone-1.0));
	ROUGHNESS=clamp(mapped_rough,0.22,1.0);
	ROUGHNESS=mix(ROUGHNESS,.27,wet_surface*.75);
	METALLIC=metal;
	AO=mix(0.78,1.0,stroke);
	AO_LIGHT_AFFECT=0.15;
}
