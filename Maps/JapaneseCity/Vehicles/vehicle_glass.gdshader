shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
varying vec3 lp;
float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
void vertex(){lp=VERTEX;}
void fragment(){
 vec2 p=UV;
 vec2 a=p-vec2(0.67,0.55);
 float angle=atan(a.y,a.x);
 float radius=length(a);
 float radial=abs(sin(angle*9.0+sin(radius*46.0)*0.24));
 float crack=(1.0-smoothstep(0.02,0.10,radial))*smoothstep(0.34,0.05,radius);
 float ring=1.0-smoothstep(0.004,0.012,abs(fract(radius*19.0)-0.5));
 crack=max(crack,ring*smoothstep(0.25,0.04,radius)*0.65);
 float grime=h(floor(p*vec2(135.0,22.0)));
 ALBEDO=mix(vec3(0.035,0.059,0.071)*(0.8+0.4*grime),vec3(0.35,0.40,0.40),crack*0.68);
 ROUGHNESS=0.26+0.24*grime;
 METALLIC=0.08;
 SPECULAR=0.57;
}
