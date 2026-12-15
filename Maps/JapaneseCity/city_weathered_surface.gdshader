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
// Irregular Voronoi fracture network in world metres. No repeating road tile grid.
float fracture(vec2 p) {
    vec2 cell=floor(p), f=fract(p);
    float first=9.0, second=9.0;
    for (int y=-1;y<=1;y++) {
        for (int x=-1;x<=1;x++) {
            vec2 g=vec2(float(x),float(y));
            vec2 id=cell+g;
            vec2 off=vec2(hash21(id),hash21(id+17.3))*0.78+0.11;
            vec2 delta=g+off-f;
            float dist=dot(delta,delta);
            if(dist<first) { second=first; first=dist; }
            else { second=min(second,dist); }
        }
    }
    return 1.0-smoothstep(0.009,0.035,second-first);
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
        float wet = smoothstep(0.31,0.70,large*0.72+medium*0.28)*horizontal;
        float aggregate = smoothstep(0.23,0.77,micro);
        float crack = fracture(p*0.82+vec2(noise2(p*1.9),noise2(p*2.1+18.0))*0.16);
        crack *= smoothstep(0.26,0.50,noise2(p*0.12))*horizontal;
        base *= mix(1.06,0.52,wet)*mix(0.78,1.20,aggregate)*mix(1.0,0.24,crack);
        base *= vec3(0.83,0.92,1.0);
        ao *= mix(1.0,0.52,crack);
        rough = mix(clamp(rough,0.59,0.96),0.085,wet);
        normal_depth = mix(1.25,0.62,wet);
        ao *= mix(0.94,1.0,medium);
    } else if (surface_kind == 1) {
        // Rain streaks, uneven mineral tone, moss accumulation near ground.
        float streak = noise2(vec2(facade.x*4.0,facade.y*0.15));
        float stain = smoothstep(0.48,0.82,streak*0.68+large*0.32);
        stain *= 1.0-horizontal;
        float moss = smoothstep(0.53,0.83,large*0.6+medium*0.4);
        moss *= mix(0.85,1.0-smoothstep(0.1,3.8,max(world_pos.y,0.0)),1.0-horizontal);
        base *= mix(0.92,0.39,stain)*mix(0.89,1.12,micro);
        base = mix(base,vec3(0.045,0.069,0.041),moss*0.65);
        rough = clamp(rough+medium*0.08,0.62,0.98);
        normal_depth = 1.45;
        base *= vec3(0.83,0.92,1.0);
        ao *= mix(1.0,0.80,stain);
    } else {
        // Dirty glazing, streaked rain residue and reflected sky highlights.
        float dirt = smoothstep(0.44,0.84,noise2(vec2(facade.x*3.4,facade.y*0.23))*0.65+medium*0.35);
        base = mix(base*vec3(0.91,1.06,1.12),vec3(0.10,0.13,0.12),dirt*0.54);
        rough = mix(0.16,0.64,dirt);
        metal = 0.14;
        normal_depth = 0.30;
        // Selected existing glass panels receive irregular dark fracture masks.
        // The original mesh already contains physical missing-pane geometry.
        vec2 panel = facade / vec2(3.2,3.6);
        vec2 local = fract(panel);
        float chance = hash21(floor(panel));
        float hole = smoothstep(0.40,0.56,noise2(facade*2.2)*0.32+0.70*(1.0-length((local-0.5)*vec2(1.25,1.0))));
        hole *= step(0.83,chance)*(1.0-horizontal);
        base = mix(base,vec3(0.012,0.018,0.022),hole*0.90);
        rough = mix(rough,0.96,hole);
        metal *= 1.0-hole;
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
