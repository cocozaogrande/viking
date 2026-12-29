shader_type spatial;
render_mode cull_disabled;
#include "res://noise.gdshaderinc"
#include "res://wind.gdshaderinc"
#include "res://inspect.gdshaderinc"
uniform vec2 body_a=vec2(0.);
uniform vec2 body_b=vec2(0.);
vec2 push(vec2 away){
 return away*max(0.,1.-length(away)/.64);
}
void vertex(){
 float mask=UV.y*UV.y;
 vec2 wind=breeze(VERTEX.xz);
 vec2 gust=.12*wind+.034*vec2(sin(wind_clock*21.+UV.x),cos(UV.x+wind_clock*15.));
 vec2 bend=mask*(gust+push(VERTEX.xz-body_a)+push(VERTEX.xz-body_b));
 VERTEX.xz+=bend;
 VERTEX.y-=length(bend)*.34;
}
void fragment(){
 float veins=sin(UV.y*34.+UV.x*9.);
 ALBEDO=COLOR.rgb*(.91+.085*veins);
 ROUGHNESS=.72+.12*veins;
 BACKLIGHT=ALBEDO*.55;
 AO=.35+.65*UV.y;
 if(!FRONT_FACING){NORMAL=-NORMAL;}
 inspect_surface(ALBEDO,EMISSION,NORMAL,ROUGHNESS,AO);
}
