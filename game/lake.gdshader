shader_type spatial;
render_mode cull_disabled;
#include "res://noise.gdshaderinc"
#include "res://wind.gdshaderinc"
varying vec3 world;
vec3 wave(vec2 p,vec2 d,float amplitude,float k){
 float phase=k*dot(p,d)-sqrt(k*9.81)*wind_clock;
 return vec3(.38*d.x*cos(phase),sin(phase),.38*d.y*cos(phase))*amplitude;
}
void vertex(){
 vec2 p=VERTEX.xz;
 VERTEX+=wave(p,direction,.085,1.47)+wave(p,vec2(direction.y,-direction.x),.041,2.7)+wave(p,normalize(direction+vec2(.2,-.6)),.056,1.9);
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec2 uv=world.xz;
 vec3 waves=texture(field,uv*.12-direction*wind_clock*.059).rgb;
 vec2 detail=texture(eddies,uv*.37-direction*.16*wind_clock).rg;
 float edge=smoothstep(9.6,10.55,length(uv)+waves.b*.66);
 vec3 plane=normalize(cross(dFdx(world),dFdy(world)));
 if(plane.y<0.)plane=-plane;
 plane.xz+=.082*(waves.rg-.5)+.065*(detail-.5);
 NORMAL=normalize(mat3(VIEW_MATRIX)*plane);
 ALBEDO=mix(vec3(.43,.52,.49),mix(vec3(.042,.115,.13),vec3(.149,.217,.245),smoothstep(11.,38.,length(uv))),edge);
 ROUGHNESS=.14+.16*waves.g;
 SPECULAR=.28;
}
