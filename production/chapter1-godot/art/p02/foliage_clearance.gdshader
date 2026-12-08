shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;
uniform sampler2D base_map : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_map : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D orm_map : filter_linear_mipmap, repeat_enable;
uniform vec3 player_world = vec3(0.0,-1000.0,0.0);
uniform bool corridor_enabled = false;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
    vec3 camera=CAMERA_POSITION_WORLD;
    float coverage=smoothstep(0.75,1.85,distance(world,camera));
    vec3 ray=player_world-camera;
    float ray_len=length(ray);
    if(corridor_enabled && ray_len>0.05 && ray_len<8.0){
        float t=dot(world-camera,ray)/dot(ray,ray);
        if(t>0.0 && t<1.05){
            float offset=length(world-(camera+ray*clamp(t,0.0,1.0)));
            coverage=min(coverage,smoothstep(0.36,0.85,offset));
        }
    }
    float threshold=fract(52.9829189*fract(dot(floor(FRAGCOORD.xy),vec2(0.06711056,0.00583715))));
    if(coverage<threshold) discard;
    vec3 base=texture(base_map,UV).rgb;
    vec3 orm=texture(orm_map,UV).rgb;
    ALBEDO=base;
    NORMAL_MAP=texture(normal_map,UV).rgb;
    NORMAL_MAP_DEPTH=0.55;
    ROUGHNESS=orm.g;
    AO=orm.r;
    BACKLIGHT=base*0.12;
}
