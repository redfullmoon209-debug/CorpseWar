shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
uniform vec4 paint : source_color = vec4(0.72,0.73,0.70,1.0);
uniform sampler2D corrosion : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 local_p;
float hash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise2(vec2 p) {
 vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f);
 return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);
}
void vertex(){local_p=VERTEX;}
void fragment(){
 vec2 p=vec2(local_p.z+local_p.x*0.41,local_p.y+local_p.x*0.17);
 float broad=noise2(p*3.1);
 float fine=noise2(p*31.0);
 float edge=1.0-smoothstep(0.26,0.96,local_p.y);
 float rust=smoothstep(0.63-edge*0.20,0.77-edge*0.20,broad*0.72+fine*0.28);
 float streak=noise2(vec2(p.x*18.0,p.y*1.8));
 vec3 dirt=texture(corrosion,p*0.8).rgb;
 ALBEDO=mix(paint.rgb*mix(0.57,1.0,streak)*mix(0.80,1.12,fine),dirt*vec3(0.68,0.46,0.32),rust);
 ROUGHNESS=mix(0.43+0.22*(1.0-streak),0.93,rust);
 METALLIC=mix(0.37,0.06,rust);
 SPECULAR=0.45;
}
