shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D base_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform int surface_kind = 0;
varying vec3 world_pos;
varying vec3 world_n;
float hash21(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}
float noise2(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i),hash21(i+vec2(1.,0.)),f.x),
        mix(hash21(i+vec2(0.,1.)),hash21(i+vec2(1.,1.)),f.x),f.y);
}
void vertex() {
    world_pos = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
    world_n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
void fragment() {
    vec3 base = texture(base_tex,UV).rgb;
    vec3 orm = texture(orm_tex,UV).rgb;
    vec3 normal_sample = texture(normal_tex,UV).rgb;
    vec2 p = world_pos.xz;
    float horizontal = smoothstep(0.38,0.82,abs(world_n.y));
    vec2 facade = vec2(world_pos.x + world_pos.z, world_pos.y);
    vec2 coord = mix(facade,p,horizontal);
    float large = noise2(coord * 0.24);
    float medium = noise2(coord * 1.7);
    float micro = noise2(coord * 31.0);
    float rough = orm.g;
    float metal = 0.0;
    float ao = orm.r;
    float normal_depth = 1.1;
    if (surface_kind == 0) {
        // Wet tire tracks and irregular damp patches: dielectric, never metallic tar.
        float wet = smoothstep(0.43,0.77,large*0.72+medium*0.28)*horizontal;
        float aggregate = smoothstep(0.23,0.77,micro);
        base *= mix(1.15,0.63,wet) * mix(0.80,1.22,aggregate);
        rough = mix(clamp(rough,0.59,0.96),0.19,wet);
        normal_depth = mix(1.25,0.62,wet);
        ao *= mix(0.94,1.0,medium);
    } else if (surface_kind == 1) {
        // Rain streaks, uneven mineral tone, moss accumulation near ground.
        float streak = noise2(vec2(facade.x*4.0,facade.y*0.15));
        float stain = smoothstep(0.48,0.82,streak*0.68+large*0.32);
        stain *= 1.0-horizontal;
        float moss = smoothstep(0.53,0.83,large*0.6+medium*0.4);
        moss *= mix(0.85,1.0-smoothstep(0.1,3.8,max(world_pos.y,0.0)),1.0-horizontal);
        base *= mix(1.12,0.60,stain)*mix(0.89,1.12,micro);
        base = mix(base,vec3(0.075,0.108,0.035),moss*0.58);
        rough = clamp(rough+medium*0.08,0.62,0.98);
        normal_depth = 1.35;
        ao *= mix(1.0,0.80,stain);
    } else {
        // Dirty glazing, streaked rain residue and reflected sky highlights.
        float dirt = smoothstep(0.44,0.84,noise2(vec2(facade.x*3.4,facade.y*0.23))*0.65+medium*0.35);
        base = mix(base*vec3(0.91,1.06,1.12),vec3(0.10,0.13,0.12),dirt*0.54);
        rough = mix(0.16,0.64,dirt);
        metal = 0.14;
        normal_depth = 0.30;
    }
    ALBEDO = max(base,vec3(0.0));
    ROUGHNESS = rough;
    METALLIC = metal;
    SPECULAR = 0.5;
    AO = ao;
    AO_LIGHT_AFFECT = 0.28;
    NORMAL_MAP = normal_sample;
    NORMAL_MAP_DEPTH = normal_depth;
}
