shader_type spatial;
#include "res://inspect.gdshaderinc"
uniform sampler2D pores : repeat_enable,filter_linear_mipmap;
uniform bool copper=false;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
 vec2 q=vec2(abs(p.x),p.y);
 float front=1.-smoothstep(-.08,-.04,p.z);
 float lip=(1.-smoothstep(.69,1.,length((q-vec2(.0,.051))/vec2(.032,.012))))*front;
 float orbit=(1.-smoothstep(.1,1.,length((q-vec2(.036,.128))/vec2(.035,.026))))*front;
 float hollow=(1.-smoothstep(.06,1.,length((q-vec2(.043,.087))/vec2(.035,.028))))*front;
 float beard=(1.-smoothstep(.052,.085,p.y-abs(p.x)*.52))*front*(1.-lip);
 vec3 grain=texture(pores,p.xy*5.+p.z*.74).rgb;
 vec3 flesh=mix(vec3(.685,.45,.337),vec3(.68,.387,.29),hollow*.59+lip);
 if(copper){flesh=mix(flesh,vec3(.37,.184,.09),beard*.88);}else{flesh=mix(flesh,vec3(.86,.626,.487),.35);}
 ALBEDO=flesh*(1.-orbit*.24)*(.85+.24*grain.z);
 AO=clamp(1.-.34*orbit-.6*(1.-smoothstep(-.02,.045,p.y)),.4,1.);
 ROUGHNESS=clamp(.60+(grain.r-.5)*.49-.18*smoothstep(.102,.14,-p.z),.31,.66);
 NORMAL=normalize(NORMAL+vec3((grain.rg-.5)*.32,0.));
 BACKLIGHT=ALBEDO*vec3(.128,.052,.034);
 inspect_surface(ALBEDO,EMISSION,NORMAL,ROUGHNESS,AO);
}
