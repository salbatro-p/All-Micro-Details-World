shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
uniform int surface_kind=0;
uniform int pattern_kind=0;
uniform float detail_strength=.65;
uniform float surface_roughness=.84;
uniform vec4 pigment_dark:source_color=vec4(.2,.2,.2,1.0);
varying vec3 local_pos;
void vertex(){local_pos=VERTEX;}
float hash2(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
float noise2(vec2 p){vec2 i=floor(p);vec2 f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash2(i),hash2(i+vec2(1.,0.)),f.x),mix(hash2(i+vec2(0.,1.)),hash2(i+vec2(1.,1.)),f.x),f.y);}
void fragment(){
	vec2 uv=UV;
	float grain=noise2(uv*vec2(78.,42.));
	float broad=noise2(uv*vec2(9.,5.));
	float brush=noise2(uv*vec2(130.,19.)+vec2(0.,broad*3.));
	float lod=1.-smoothstep(.008,.045,max(length(dFdx(uv)),length(dFdy(uv))));
	vec3 color=COLOR.rgb;
	float mask=0.;
	if(pattern_kind==1){mask=smoothstep(.52,.76,sin(uv.y*44.+sin(uv.x*18.)*1.5+noise2(uv*12.)*.8));}
	else if(pattern_kind==2||pattern_kind==3||pattern_kind==4){
		vec2 grid=uv*vec2(12.,10.);
		vec2 c=floor(grid);
		vec2 q=fract(grid)-.5+vec2(hash2(c),hash2(c+3.))*.26-.13;
		float r=length(q*vec2(1.,1.2));
		float edge=1.-smoothstep(.19,.29,r+(noise2(uv*64.)-.5)*.085);
		if(pattern_kind==3)edge*=smoothstep(.08,.16,r);
		if(pattern_kind==4)edge=1.-smoothstep(.30,.42,r);
		mask=edge;
	}
	color=mix(color,pigment_dark.rgb,mask*.82);
	float relief=0.;
	float rough=surface_roughness;
	if(surface_kind==1){
		float strands=noise2(vec2(uv.x*180.+sin(uv.y*11.)*2.,uv.y*24.));
		relief=(strands-.5)*.7;
		rough=.91;
	}else if(surface_kind==2){
		float barbs=sin(uv.y*120.+abs(uv.x-.5)*45.);
		relief=barbs*.18+(brush-.5)*.24;
		rough=.78;
	}else if(surface_kind==3){
		vec2 cell=uv*vec2(45.,33.);
		cell.x+=mod(floor(cell.y),2.)*.5;
		vec2 f=fract(cell)-.5;
		relief=1.-smoothstep(.28,.49,length(f*vec2(1.,.9)));
		rough=.70;
	}else if(surface_kind==4){
		relief=(grain-.5)*.2;
		rough=.32;
	}else if(surface_kind==5){
		relief=(grain-.5)*.48;
		rough=.56;
	}else if(surface_kind==6){
		relief=(brush-.5)*.24;
		rough=.46;
	}
	float tone=mix(broad,brush,.46);
	vec3 temperature=mix(vec3(.82,.92,1.035),vec3(1.13,1.045,.91),smoothstep(.22,.78,tone));
	ALBEDO=color*temperature*(.91+.15*tone+relief*.12*lod*detail_strength);
	ROUGHNESS=clamp(rough+(grain-.5)*.14,.19,.98);
	SPECULAR=surface_kind==4||surface_kind==6?.52:.30;
	AO=clamp(.86+.14*broad-relief*.06,0.,1.);
	AO_LIGHT_AFFECT=.12;
}
