shader_type spatial;
render_mode fog_disabled,unshaded,cull_disabled,depth_draw_never,blend_add;
#include "res://noise.gdshaderinc"
#include "res://wind.gdshaderinc"
uniform float phase=0.;
void vertex(){
 vec2 p=MODEL_MATRIX[3].xz;
 vec2 push=breeze(p);
 vec3 offset=vec3(push.x,0.,push.y)*pow(1.-UV.y,2.)*.29;
 MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
 VERTEX+=mat3(VIEW_MATRIX)*offset;
}
void fragment(){
 vec2 p=vec2(UV.x-.5,1.-UV.y);
 vec3 f=texture(field,p*vec2(.38,.15)+vec2(phase,-wind_clock*.34)).rga;
 float r=length(vec2(p.x+(f.x-.5)*.27*p.y,(p.y-.28)*.49));
 float core=1.-smoothstep(.009,.27,r+.17*(f.b-.35)+p.y*.116);
 ALBEDO=mix(vec3(1.,.17,.016),vec3(1.,.84,.27),smoothstep(.3,.96,core));
 float mask=core*1.7+.29*exp(-r*r*30.);
 mask*=smoothstep(0.,.092,p.y)*(1.-smoothstep(.8,1.,p.y));
 if(mask<.003)discard;
 ALBEDO*=mask;
 ALPHA=1.;
}
