shader_type sky;
float hash2(vec2 p) {
    return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);
}
float cloud(vec2 p) {
    vec2 i=floor(p), f=fract(p);
    f=f*f*(3.0-2.0*f);
    return mix(mix(hash2(i),hash2(i+vec2(1.,0.)),f.x),mix(hash2(i+vec2(0.,1.)),hash2(i+vec2(1.)),f.x),f.y);
}
void sky() {
    vec3 ray=normalize(EYEDIR);
    vec2 p=ray.xz/max(0.22,ray.y+0.32);
    float n=0.60*cloud(p*2.0)+0.27*cloud(p*5.0+17.0)+0.13*cloud(p*12.0+31.0);
    vec3 clouds=mix(vec3(0.26,0.32,0.37),vec3(0.63,0.71,0.77),smoothstep(0.15,0.90,n));
    vec3 horizon=vec3(0.49,0.56,0.61);
    COLOR=mix(horizon,clouds,smoothstep(0.0,0.40,ray.y));
    COLOR=mix(vec3(0.14,0.17,0.19),COLOR,smoothstep(-0.35,0.04,ray.y));
}
