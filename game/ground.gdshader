shader_type spatial;
varying vec3 world;
float hash(vec2 p){
 return fract(sin(dot(p,vec2(47.3,191.7)))*43758.54);
}
float noise(vec2 p){
 vec2 i=floor(p),f=fract(p);
 f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 p=world.xz;
 float grain=.5*noise(p*1.5)+.28*noise(p*5.)+.15*noise(p*24.)+.07*noise(p*120.);
 float r=length(p);
 float water=smoothstep(.52,.72,grain);
 vec3 col=mix(vec3(.115,.119,.145),vec3(.32,.27,.235),grain);
 col=mix(col,vec3(.29,.37,.45),water);
 float line=min(abs(r-8.06),abs(r-7.91));
 float paint=(1.-smoothstep(.021,.039,line))*smoothstep(.26,.48,grain);
 ALBEDO=mix(col,vec3(.97,.71,.41),paint);
 ROUGHNESS=.93-.74*water;
 METALLIC=water*.43;
}
