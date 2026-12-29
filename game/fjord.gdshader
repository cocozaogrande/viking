shader_type sky;
uniform int region=0;
uniform sampler2D coast : source_color,filter_linear_mipmap;
uniform sampler2D fjord : source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D field : repeat_enable,filter_linear_mipmap;
uniform float cloudiness=.18;
uniform float focus_bias=.65;
uniform vec3 sunlight=vec3(.55,.34,-.76);
void sky(){
 vec3 v=EYEDIR;
 float y=asin(clamp(v.y,-1.,1.));
 vec2 uv=vec2(atan(v.x,-v.z)/6.2831853+.5,.685-y*.96);
 uv.y=clamp(uv.y,.001,.998);
 vec3 scene=textureLod(fjord,uv,AT_CUBEMAP_PASS?0.:focus_bias).rgb;
 float seam=smoothstep(.0,.016,min(uv.x,1.-uv.x));
 scene=mix(textureLod(fjord,vec2(.008,uv.y),AT_CUBEMAP_PASS?0.:focus_bias).rgb,scene,seam);
 float d=clamp(dot(v,sunlight),0.,1.);
 vec3 haze=mix(vec3(.55,.59,.65),vec3(.91,.69,.465),pow(d,6.)*(1.-cloudiness));
 float high=smoothstep(.23,.63,v.y);
 vec2 coord=v.xz/max(.1,v.y+.38)*.64;
 vec3 weather=texture(field,coord).rga;
 float cover=smoothstep(.25,.72,weather.z+.45*cloudiness);
 vec3 sky_color=mix(vec3(.46,.61,.78),vec3(.82,.79,.74),cover);
 scene=mix(scene,sky_color,high*.89);
 scene=mix(scene,vec3(dot(scene,vec3(.28,.57,.15)))*vec3(.81,.94,1.04),cloudiness*.64);
 scene=mix(scene,haze,(.19+.17*cloudiness)*exp(-2.*abs(v.y-.08)));
 scene+=vec3(.91,.57,.29)*(pow(d,31.)*.31+pow(d,218.)*.44)*(1.-cloudiness);
 if(region>0){
  float turn=atan(v.x,-v.z)-.54;
  float u=1.-abs(fract(turn/6.2831853+.348)*2.-1.);
  float elevation=region==1?.773:region==2?.751:.693;
  float q=elevation-y*(region==1?3.08:region==3?2.85:1.91);
  float lod=AT_CUBEMAP_PASS?0.:focus_bias*.67;
  vec3 vista=textureLod(coast,vec2(.006+.988*u,(float(region-1)+clamp(q,.026,.976))/3.),lod).rgb;
  vec3 zenith=region==1?vec3(.58,.61,.64):region==2?vec3(.18,.24,.092):vec3(.085,.36,.63);
  scene=mix(vista,zenith,1.-smoothstep(-.15,.1,q));
  scene=mix(scene,region==2?vec3(.17,.21,.091):haze,.075);
 }
 if(AT_CUBEMAP_PASS){
  scene=mix(scene,vec3(.28,.232,.198),1.-smoothstep(-.55,-.15,v.y));
 }
 COLOR=scene;
}
