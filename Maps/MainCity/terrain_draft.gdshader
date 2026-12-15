shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
// Neutral default: recolor materials without modifying approved geometry.
uniform vec3 city_tint : source_color = vec3(1.0);
uniform vec3 forest_tint : source_color = vec3(1.0);
uniform vec3 horizon_tint : source_color = vec3(1.0);
uniform sampler2D japanese_asphalt : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D japanese_orm : filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 p;
void vertex(){p=VERTEX;}
float hash(vec2 a){return fract(sin(dot(a,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 a){vec2 i=floor(a),f=fract(a);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);}
void fragment(){
 float grain=n(p.xz*16.0);
 float patch=n(p.xz*0.58);
 float a=atan(p.z,p.x);
 float edge=72.0+31.0*pow(max(0.0,-cos(a)),4.0)+3.0*sin(a*3.0)+2.0*cos(a*5.0);
 float city=1.0-smoothstep(edge-3.0,edge+3.0,length(p.xz));
 float far_mix=smoothstep(248.0,252.0,max(abs(p.x),abs(p.z)));
 vec3 tint=mix(mix(forest_tint,city_tint,city),horizon_tint,far_mix);
 vec3 original=COLOR.rgb*mix(0.70,1.15,patch)*mix(0.82,1.14,grain)*tint;
 vec2 uv=p.xz*0.23;
 vec3 asphalt=texture(japanese_asphalt,uv).rgb;
 float weather=n(p.xz*0.19);
 float fine=n(p.xz*2.7);
 float road=1.0-smoothstep(3.5,6.8,min(abs(p.x),abs(p.z)));
 road*=smoothstep(19.0,26.0,length(p.xz));
 float damp=smoothstep(0.50,0.83,weather*0.7+fine*0.3);
 float crack=1.0-smoothstep(0.009,0.028,abs(n(p.xz*0.83)+fine*0.13-0.57));
 crack*=smoothstep(0.35,0.62,weather);
 vec3 aged=mix(vec3(0.31,0.32,0.30),asphalt*vec3(0.95,0.98,1.0),0.72);
 aged*=mix(0.78,1.12,weather)*mix(1.0,0.60,crack)*mix(1.0,0.77,damp);
 float blend=city*mix(0.30,0.50,road);
 ALBEDO=mix(original,aged,blend);
 float asphalt_rough=texture(japanese_orm,uv).g;
 ROUGHNESS=mix(0.94,clamp(asphalt_rough-damp*0.18,0.53,0.95),blend);
 SPECULAR=mix(0.22,0.35,blend);
 METALLIC=0.0;
}
