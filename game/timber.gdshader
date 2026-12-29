shader_type spatial;
uniform sampler2D wood : source_color, filter_linear_mipmap, repeat_enable;
varying vec3 p;
varying vec3 n;
void vertex(){
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 n=MODEL_NORMAL_MATRIX*NORMAL;
}
void fragment(){
 vec2 uv=abs(n.y)>.75?p.xz:vec2(abs(n.x)>.65?p.z:p.x,p.y);
 vec3 grain=texture(wood,uv*vec2(.42,.66)).rgb;
 ALBEDO=COLOR.rgb*(.43+grain*1.4)*(.58+.42*smoothstep(0.,.86,p.y));
 ROUGHNESS=.92-grain.g*.38;
 if(COLOR.r>.94 && COLOR.b<.25){EMISSION=vec3(1.,.39,.065)*.62;}
}
