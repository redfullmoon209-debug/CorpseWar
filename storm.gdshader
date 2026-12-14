shader_type sky;
uniform sampler2D field : repeat_enable, filter_linear_mipmap;
void sky(){
 vec3 d=EYEDIR;
 vec2 p=d.xz/(.14+max(0.,d.y))*.16;
 float v=texture(field,p*.37+vec2(TIME*.0006,0.)).r*.64+texture(field,p*1.6).g*.26+texture(field,p*5.).b*.10;
 float r=distance(d,normalize(vec3(-.5,.32,-1.)));
 vec3 sky=mix(vec3(.32,.36,.405),vec3(.035,.064,.098),smoothstep(-.02,.72,d.y));
 sky*=.52+smoothstep(.31,.83,v)*.69;
 sky+=vec3(1.,.68,.38)*(.3*exp(-4.*r)+1.2*exp(-21.*r))*smoothstep(.25,.68,v);
 COLOR=mix(vec3(.13,.155,.18),sky,smoothstep(-.18,.035,d.y));
}
