shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene_color:hint_screen_texture,filter_linear;
uniform bool cloudy=false;
void fragment(){
 vec3 src=texture(scene_color,SCREEN_UV).rgb;
 float luma=dot(src,vec3(.2126,.7152,.0722));
 vec3 grade=mix(vec3(luma),src,cloudy?.91:.88);
 grade+=vec3(.008,.014,.023)*(1.-smoothstep(.03,.46,luma));
 vec2 p=SCREEN_UV-.5;
 float grain=fract(52.982*fract(dot(FRAGCOORD.xy+floor(TIME*24.),vec2(.06711,.00584))));
 COLOR=vec4(grade*(1.-.115*smoothstep(.08,.51,dot(p,p)))+(grain-.5)*.009,1.);
}
